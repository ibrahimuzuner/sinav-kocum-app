import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/assignment_model.dart';
import '../models/coach_message_model.dart';
import '../models/institution_model.dart';
import '../models/mock_exam_model.dart';
import '../models/question_log_model.dart';
import '../models/schedule_item_model.dart';
import '../models/student_study_stats_model.dart';
import '../models/study_session_model.dart';
import '../models/user_profile_model.dart';
import '../utils/form_submit_helper.dart';
import '../utils/turkey_cities.dart';

/// Firebase Cloud Firestore Senkronizasyon ve E-posta Doğrulama Servisi
/// Bu servis, öğrenci ve öğretmen kayıtlarını, hedef bölüm ve puanlarını,
/// 3 aylık deneme ve üyelik durumunu, ödevleri, mesajları ve çalışma istatistiklerini
/// Firebase Cloud Firestore'a senkronize eder.
/// Hem yerel SDK hem de Web/Çapraz Platform için doğrudan Firestore REST API desteği içerir.
enum AuthVerifyResult {
  valid,
  wrongPassword,
  userNotFound,
  networkError,
}

/// Firebase Authentication sosyal giriş (signInWithIdp) sonucu
class IdpSignInResult {
  final String email;
  final String localId;
  final String idToken;
  final String refreshToken;
  final String? displayName;
  final bool isNewUser;

  const IdpSignInResult({
    required this.email,
    required this.localId,
    required this.idToken,
    required this.refreshToken,
    this.displayName,
    this.isNewUser = false,
  });
}

class AppFirebaseService {
  static final AppFirebaseService _instance = AppFirebaseService._internal();
  factory AppFirebaseService() => _instance;
  AppFirebaseService._internal();

  static const String _apiKey = 'AIzaSyB0gbVTJWYKLFQBUQWgbalCqg4qV1azOUE';
  static const String _projectId = 'sinavkocum-2e212';
  static const String _restBaseUrl =
      'https://firestore.googleapis.com/v1/projects/$_projectId/databases/(default)/documents';

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Firebase başlatma denemesi bittiğinde (başarılı ya da değil) tamamlanır.
  /// Oturum gerektiren istekler bunu bekler; aksi halde açılışta ilk istekler
  /// kimliksiz gider ve veritabanı kuralları tarafından reddedilir.
  final Completer<void> _readyCompleter = Completer<void>();
  Future<void> get whenReady => _readyCompleter.future;

  /// main.dart Firebase başlatmayı bitirdiğinde (hata olsa bile) çağırır
  void markReady() {
    if (!_readyCompleter.isCompleted) _readyCompleter.complete();
  }

  fb_auth.FirebaseAuth? get _auth =>
      Firebase.apps.isNotEmpty ? fb_auth.FirebaseAuth.instance : null;

  /// Giriş yapmış Firebase Authentication kullanıcısının kimliği (yoksa null)
  String? get currentAuthUid => _auth?.currentUser?.uid;

  /// Giriş yapmış Firebase Authentication kullanıcısının e-postası (yoksa null)
  String? get currentAuthEmail => _auth?.currentUser?.email?.trim().toLowerCase();

  static const Map<String, String> _jsonHeaders = {'Content-Type': 'application/json'};

  /// Firestore REST istekleri için kimlik bilgili başlıklar
  Future<Map<String, String>> _authHeaders() async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    try {
      final token = await _auth?.currentUser?.getIdToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      debugPrint('ID token alınamadı: $e');
    }
    return headers;
  }

  FirebaseFirestore? _firestore;

  /// Kod karşılaştırması için Türkçe karakter ve boşluk/tire farklarını temizler
  static String normalizeMatchCode(String raw) {
    final upper = raw
        .trim()
        .replaceAll('ı', 'I')
        .replaceAll('i', 'I')
        .replaceAll('İ', 'I')
        .toUpperCase();
    // Boşluk, görünmez boşluk, alt tire vb. kaldır; tireyi standart tut
    final compact = upper.replaceAll(RegExp(r'[\s_\u200B-\u200D\uFEFF]+'), '');
    return compact;
  }

  /// Verilen ham kod ve önek ("KRM" veya "KOC") için olası arama adaylarını üretir
  static List<String> buildCodeCandidates(String raw, String prefix) {
    final normalized = normalizeMatchCode(raw);
    if (normalized.isEmpty) return [];

    final cleanPrefix = prefix.toUpperCase();
    final alnumOnly = normalized.replaceAll('-', '');
    final candidates = <String>{normalized};

    if (alnumOnly.startsWith(cleanPrefix) && alnumOnly.length > cleanPrefix.length) {
      final suffix = alnumOnly.substring(cleanPrefix.length);
      candidates.add('$cleanPrefix-$suffix');
      candidates.add('$cleanPrefix$suffix');
    } else if (RegExp(r'^[A-Z0-9]+$').hasMatch(alnumOnly) && !alnumOnly.startsWith(cleanPrefix)) {
      candidates.add('$cleanPrefix-$alnumOnly');
    }
    return candidates.toList();
  }

  /// Firebase başlatma kontrolü
  Future<void> init() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firestore = FirebaseFirestore.instance;
        _isInitialized = true;
        // Kayıtlı oturumun (telefon/tarayıcı hafızasından) geri yüklenmesini bekle
        try {
          await fb_auth.FirebaseAuth.instance
              .authStateChanges()
              .first
              .timeout(const Duration(seconds: 3));
        } catch (_) {}
        debugPrint('AppFirebaseService: Firebase Firestore başarıyla bağlandı ve hazır.');
      } else {
        debugPrint('AppFirebaseService: Henüz Firebase başlatılmamış (REST API devrede).');
      }
    } catch (e) {
      debugPrint('AppFirebaseService init hatası (REST API ile devam edilecek): $e');
      _isInitialized = false;
    }
  }

  /// Ortak alan güncelleme yardımcısı (hem SDK hem REST API için tek alan/çoklu alan updateMask desteği)
  Future<bool> _patchUserFields(String userId, Map<String, dynamic> fields) async {
    if (userId.isEmpty || fields.isEmpty) return false;

    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('users').doc(userId).set(
              fields,
              SetOptions(merge: true),
            );
        return true;
      } catch (e) {
        debugPrint('_patchUserFields SDK hatası, REST deneniyor: $e');
      }
    }

    try {
      final maskParams = fields.keys
          .map((k) => 'updateMask.fieldPaths=${Uri.encodeComponent(k)}')
          .join('&');
      final uri = Uri.parse('$_restBaseUrl/users/$userId?$maskParams&key=$_apiKey');
      final restFields = _toFirestoreRestFields(fields);
      final resp = await http.patch(
        uri,
        headers: await _authHeaders(),
        body: jsonEncode({'fields': restFields}),
      );
      return resp.statusCode == 200 || resp.statusCode == 201;
    } catch (e) {
      debugPrint('_patchUserFields REST hatası: $e');
    }
    return false;
  }

  /// Öğrenci veya Öğretmen profilini Firebase Cloud Firestore'a senkronize eder.
  ///
  /// [isNewAccount] sadece ilk kayıtta true olmalı: üyelik/rol/deneme süresi gibi
  /// alanları yalnızca yönetici değiştirebilir, bu yüzden normal güncellemelerde gönderilmez.
  Future<bool> syncUserProfile(UserProfileModel profile, {bool isNewAccount = false}) async {
    final cleanEmail = profile.email.toLowerCase().trim();
    final docData = <String, dynamic>{
      'id': profile.id,
      'email': cleanEmail,
      'firstName': profile.firstName,
      'lastName': profile.lastName,
      'fullName': profile.fullName,
      'birthDate': profile.birthDate.toIso8601String(),
      'targetExam': profile.targetExam,
      'targetDepartment': profile.targetDepartment,
      'targetScore': profile.targetScore,
      'targetNet': profile.targetNet,
      'dailyTargetHours': profile.dailyTargetHours,
      'isEmailVerified': profile.isEmailVerified,
      'coachNote': profile.coachNote ?? '',
      'coachNoteUpdatedAt': profile.coachNoteUpdatedAt?.toIso8601String() ?? '',
      'teacherCode': profile.teacherCode ?? '',
      'teacherId': profile.teacherId ?? '',
      'teacherName': profile.teacherName ?? '',
      'teacherEmail': profile.teacherEmail ?? '',
      if (profile.studyStatsJson != null) 'studyStatsJson': profile.studyStatsJson,
      if (profile.assignmentsJson != null) 'assignmentsJson': profile.assignmentsJson,
      if (profile.messagesJson != null) 'messagesJson': profile.messagesJson,
      if (profile.mockExamsJson != null) 'mockExamsJson': profile.mockExamsJson,
      if (profile.questionLogsJson != null) 'questionLogsJson': profile.questionLogsJson,
      if (profile.studySessionsJson != null) 'studySessionsJson': profile.studySessionsJson,
      if (profile.scheduleItemsJson != null) 'scheduleItemsJson': profile.scheduleItemsJson,
      if (profile.institutionId != null) 'institutionId': profile.institutionId,
      if (profile.institutionName != null) 'institutionName': profile.institutionName,
      if (profile.institutionRole != null) 'institutionRole': profile.institutionRole,
      if (profile.institutionStatus != null) 'institutionStatus': profile.institutionStatus,
      if (profile.institutionLogoBase64 != null) 'institutionLogoBase64': profile.institutionLogoBase64,
      if (profile.schoolName != null) 'schoolName': profile.schoolName,
      if (profile.gradeLevel != null) 'gradeLevel': profile.gradeLevel,
      // passwordHash buluta YÜKLENMEZ: şifre doğrulaması Firebase Authentication ile yapılıyor.
      'platform': kIsWeb ? 'web' : 'mobile',
      if (currentAuthUid != null && currentAuthEmail == cleanEmail) 'authUid': currentAuthUid,
      if (isNewAccount) ...{
        'isPremium': profile.isPremium,
        'membershipPlan': profile.membershipPlan,
        'createdAt': profile.createdAt.toIso8601String(),
        'role': profile.role,
        'trialEndsAt': profile.effectiveTrialEndDate.toIso8601String(),
      },
    };

    // 1. Önce Firestore SDK ile dene
    if (_isInitialized && _firestore != null) {
      try {
        final sdkData = Map<String, dynamic>.from(docData);
        sdkData['lastActiveAt'] = FieldValue.serverTimestamp();

        await _firestore!
            .collection('users')
            .doc(profile.id)
            .set(sdkData, SetOptions(merge: true));

        if (cleanEmail.isNotEmpty) {
          final emailDocId = cleanEmail.replaceAll('.', '_');
          await _firestore!.collection('user_emails').doc(emailDocId).set({
            'userId': profile.id,
            'email': cleanEmail,
            'fullName': profile.fullName,
            'teacherCode': profile.teacherCode ?? '',
            'teacherId': profile.teacherId ?? '',
            'targetDepartment': profile.targetDepartment,
            'isEmailVerified': profile.isEmailVerified,
            if (isNewAccount) 'role': profile.role,
            if (isNewAccount) 'isPremium': profile.isPremium,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        debugPrint('AppFirebaseService: Profil SDK ile Firestore\'a yüklendi: $cleanEmail');
        return true;
      } catch (e) {
        debugPrint('AppFirebaseService: SDK senkronizasyon hatası, REST deneniyor: $e');
      }
    }

    // 2. SDK yoksa veya başarısız olduysa Firestore REST API ile kaydet
    try {
      // updateMask olmadan PATCH tüm belgeyi değiştirir ve listede olmayan alanları
      // (premiumExpiresAt, pendingTeacher* vb.) SİLER. Sadece gönderilen alanları güncelle.
      final userMask = docData.keys
          .map((k) => 'updateMask.fieldPaths=${Uri.encodeComponent(k)}')
          .join('&');
      final userUri = Uri.parse('$_restBaseUrl/users/${profile.id}?$userMask&key=$_apiKey');
      final restFields = _toFirestoreRestFields(docData);
      final resp = await http.patch(
        userUri,
        headers: await _authHeaders(),
        body: jsonEncode({'fields': restFields}),
      );

      if (cleanEmail.isNotEmpty) {
        final emailDocId = cleanEmail.replaceAll('.', '_');
        final emailData = <String, dynamic>{
          'userId': profile.id,
          'email': cleanEmail,
          'fullName': profile.fullName,
          'teacherCode': profile.teacherCode ?? '',
          'teacherId': profile.teacherId ?? '',
          'targetDepartment': profile.targetDepartment,
          'isEmailVerified': profile.isEmailVerified,
          if (isNewAccount) 'role': profile.role,
          if (isNewAccount) 'isPremium': profile.isPremium,
        };
        final emailMask = emailData.keys.map((k) => 'updateMask.fieldPaths=$k').join('&');
        final emailUri = Uri.parse('$_restBaseUrl/user_emails/$emailDocId?$emailMask&key=$_apiKey');
        final emailFields = _toFirestoreRestFields(emailData);
        await http.patch(
          emailUri,
          headers: await _authHeaders(),
          body: jsonEncode({'fields': emailFields}),
        );
      }

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        debugPrint('AppFirebaseService: Profil REST API ile Firestore\'a yüklendi: $cleanEmail');
        return true;
      }
    } catch (e) {
      debugPrint('AppFirebaseService: REST sync hatası: $e');
    }

    return false;
  }

  /// Öğrencinin anlık çalışma istatistik özetini buluta kaydeder
  Future<bool> syncStudentStudyStats(String userId, StudentStudyStatsModel stats) async {
    final jsonStr = jsonEncode(stats.toJson());
    return _patchUserFields(userId, {'studyStatsJson': jsonStr});
  }

  /// E-posta adresine göre Firestore'dan kullanıcı profili sorgular.
  Future<UserProfileModel?> fetchProfileByEmail(String email) async {
    final cleanEmail = email.toLowerCase().trim();

    // 1. Önce Firestore SDK ile dene
    if (_isInitialized && _firestore != null) {
      try {
        final emailDocId = cleanEmail.replaceAll('.', '_');
        final emailDoc = await _firestore!.collection('user_emails').doc(emailDocId).get();
        if (emailDoc.exists && emailDoc.data()?['userId'] != null) {
          final targetUserId = emailDoc.data()!['userId'] as String;
          if (targetUserId.isNotEmpty) {
            final userDoc = await _firestore!.collection('users').doc(targetUserId).get();
            if (userDoc.exists && userDoc.data() != null) {
              return UserProfileModel.fromJson(userDoc.data()!);
            }
          }
        }

        final querySnapshot = await _firestore!
            .collection('users')
            .where('email', isEqualTo: cleanEmail)
            .limit(1)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          final data = querySnapshot.docs.first.data();
          return UserProfileModel.fromJson(data);
        }
      } catch (e) {
        debugPrint('AppFirebaseService SDK fetch hatası, REST deneniyor: $e');
      }
    }

    // 2. REST API ile user_emails indeksinden doğrudan getir
    try {
      final emailDocId = cleanEmail.replaceAll('.', '_');
      final emailUri = Uri.parse('$_restBaseUrl/user_emails/$emailDocId?key=$_apiKey');
      final emailResp = await http.get(emailUri, headers: await _authHeaders());

      if (emailResp.statusCode == 200) {
        final emailData = jsonDecode(emailResp.body) as Map<String, dynamic>;
        final flatEmail = _flattenFirestoreFields(emailData['fields'] as Map<String, dynamic>? ?? {});
        final userId = flatEmail['userId'] as String?;

        if (userId != null && userId.isNotEmpty) {
          final userUri = Uri.parse('$_restBaseUrl/users/$userId?key=$_apiKey');
          final userResp = await http.get(userUri, headers: await _authHeaders());
          if (userResp.statusCode == 200) {
            final userData = jsonDecode(userResp.body) as Map<String, dynamic>;
            final flatUser = _flattenFirestoreFields(userData['fields'] as Map<String, dynamic>? ?? {});
            return UserProfileModel.fromJson(flatUser);
          }
        }
      }

      // 3. user_emails'de bulunamadıysa users koleksiyonunu tara
      final allUsers = await fetchAllUsers();
      for (final u in allUsers) {
        if (u.email.toLowerCase().trim() == cleanEmail) {
          return u;
        }
      }
    } catch (e) {
      debugPrint('AppFirebaseService REST fetch hatası: $e');
    }

    return null;
  }

  /// Kullanıcının güncel bulut bilgilerini çeker (isPremium, coachNote, ödevler, mesajlar vb.)
  Future<Map<String, dynamic>?> fetchCloudUserData(String userId) async {
    if (_isInitialized && _firestore != null) {
      try {
        final doc = await _firestore!.collection('users').doc(userId).get();
        if (doc.exists && doc.data() != null) {
          return doc.data();
        }
      } catch (e) {
        debugPrint('fetchCloudUserData SDK hatası: $e');
      }
    }

    try {
      final userUri = Uri.parse('$_restBaseUrl/users/$userId?key=$_apiKey');
      final resp = await http.get(userUri, headers: await _authHeaders());
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        return _flattenFirestoreFields(data['fields'] as Map<String, dynamic>? ?? {});
      }
    } catch (e) {
      debugPrint('fetchCloudUserData REST hatası: $e');
    }
    return null;
  }

  /// Hayalet veya kimliksiz (isim, soyisim ve e-posta boş) dokümanları filtreler
  static bool isValidUserProfile(UserProfileModel u) {
    if (u.id.trim().isEmpty) return false;
    final hasName = u.firstName.trim().isNotEmpty || u.lastName.trim().isNotEmpty;
    final hasEmail = u.email.trim().isNotEmpty;
    return hasName || hasEmail;
  }

  /// Tüm kayıtlı kullanıcıları Firestore'dan çeker
  Future<List<UserProfileModel>> fetchAllUsers() async {
    final List<UserProfileModel> users = [];

    if (_isInitialized && _firestore != null) {
      try {
        final snap = await _firestore!.collection('users').get();
        for (final doc in snap.docs) {
          try {
            final parsed = UserProfileModel.fromJson(doc.data());
            if (isValidUserProfile(parsed)) {
              users.add(parsed);
            }
          } catch (e) {
            debugPrint('fetchAllUsers doc parse hatası (${doc.id}): $e');
          }
        }
        if (users.isNotEmpty) {
          users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return users;
        }
      } catch (e) {
        debugPrint('AppFirebaseService fetchAllUsers SDK hatası: $e');
      }
    }

    try {
      final uri = Uri.parse('$_restBaseUrl/users?pageSize=500&key=$_apiKey');
      final resp = await http.get(uri, headers: await _authHeaders());
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final docs = data['documents'] as List? ?? [];
        for (final doc in docs) {
          if (doc is Map && doc.containsKey('fields')) {
            try {
              final flat = _flattenFirestoreFields(doc['fields'] as Map<String, dynamic>);
              final parsed = UserProfileModel.fromJson(flat);
              if (isValidUserProfile(parsed)) {
                users.add(parsed);
              }
            } catch (e) {
              debugPrint('fetchAllUsers REST doc parse hatası: $e');
            }
          }
        }
      }
    } catch (e) {
      debugPrint('AppFirebaseService fetchAllUsers REST hatası: $e');
    }

    users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return users;
  }

  /// Koç Kodu ile Öğretmeni bulur
  Future<UserProfileModel?> findTeacherByCode(String code) async {
    final candidates = buildCodeCandidates(code, 'KOC');
    if (candidates.isEmpty) return null;
    final normalizedTargets = candidates.map((c) => c.replaceAll('-', '')).toSet();

    if (_isInitialized && _firestore != null) {
      try {
        final snap = await _firestore!
            .collection('users')
            .where('teacherCode', whereIn: candidates.take(10).toList())
            .limit(5)
            .get();
        for (final doc in snap.docs) {
          try {
            final u = UserProfileModel.fromJson(doc.data());
            if (u.isTeacher) return u;
          } catch (e) {
            debugPrint('findTeacherByCode doc parse hatası (${doc.id}): $e');
          }
        }
      } catch (e) {
        debugPrint('findTeacherByCode SDK hatası: $e');
      }
    }

    final allUsers = await fetchAllUsers();
    for (final u in allUsers) {
      if (!u.isTeacher) continue;
      final tc = normalizeMatchCode(u.teacherCode ?? '').replaceAll('-', '');
      if (tc.isNotEmpty && normalizedTargets.contains(tc)) {
        return u;
      }
    }
    return null;
  }

  /// Öğretmene bağlı tüm öğrencileri getirir.
  /// Eğer öğretmen bir kuruma bağlıysa (veya [institutionId] verilmişse),
  /// kurumdaki tüm koçlara bağlı veya kurum havuzundaki tüm öğrencileri de kapsar.
  Future<List<UserProfileModel>> fetchStudentsForTeacher(String teacherId, {String? institutionId}) async {
    if (teacherId.isEmpty) return [];
    final all = await fetchAllUsers();

    // 1. Doğrudan bu öğretmene bağlı öğrenciler
    final direct = all
        .where((u) => u.teacherId == teacherId && u.id != teacherId && !u.isTeacher)
        .toList();

    // 2. Kurum kimliği kontrolü
    String? effectiveInstId = institutionId;
    if (effectiveInstId == null || effectiveInstId.isEmpty) {
      final teacherObj = all.where((u) => u.id == teacherId).firstOrNull;
      if (teacherObj != null && teacherObj.hasInstitution && teacherObj.isInstitutionApproved) {
        effectiveInstId = teacherObj.institutionId;
      }
    }

    if (effectiveInstId != null && effectiveInstId.isNotEmpty) {
      // Kurumdaki onaylı koçların ID seti
      final instCoaches = all
          .where((u) => u.isTeacher && u.institutionId == effectiveInstId && u.isInstitutionApproved)
          .map((c) => c.id)
          .toSet();
      instCoaches.add(teacherId);

      final Map<String, UserProfileModel> uniqueMap = {};
      for (final s in direct) {
        uniqueMap[s.id] = s;
      }

      for (final u in all) {
        if (u.isTeacher || u.id == teacherId) continue;
        final belongsByInst = u.institutionId == effectiveInstId;
        final belongsByCoach = u.teacherId != null && instCoaches.contains(u.teacherId);
        if (belongsByInst || belongsByCoach) {
          uniqueMap[u.id] = u;
        }
      }

      final merged = uniqueMap.values.toList();
      merged.sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
      return merged;
    }

    direct.sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
    return direct;
  }

  /// Öğretmen, e-posta adresi ile öğrenciyi kendi altına ekler
  /// Dönüş: {'status': 'linked' | 'invited' | 'already_linked' | 'is_teacher' | 'error', 'student': UserProfileModel?}
  Future<Map<String, dynamic>> linkStudentToTeacherByEmail({
    required String studentEmail,
    required UserProfileModel teacher,
  }) async {
    final cleanEmail = studentEmail.toLowerCase().trim();
    if (cleanEmail.isEmpty) return {'status': 'error'};

    final student = await fetchProfileByEmail(cleanEmail);

    if (student != null) {
      if (student.id == teacher.id || student.isTeacher) {
        return {'status': 'is_teacher'};
      }
      if (student.teacherId == teacher.id) {
        return {'status': 'already_linked', 'student': student};
      }

      final patchData = <String, dynamic>{
        'teacherId': teacher.id,
        'teacherName': teacher.fullName,
        'teacherEmail': teacher.email,
        if (teacher.hasInstitution && teacher.isInstitutionApproved) ...{
          'institutionId': teacher.institutionId,
          'institutionName': teacher.institutionName,
          'institutionRole': 'student',
          'institutionStatus': teacher.institutionStatus ?? 'approved',
        },
      };

      final ok = await _patchUserFields(student.id, patchData);

      if (ok) {
        if (teacher.hasInstitution && teacher.isInstitutionApproved) {
          syncInstitutionMembersAndStudents(teacher.institutionId!);
        }
        final updated = student.copyWith(
          teacherId: teacher.id,
          teacherName: teacher.fullName,
          teacherEmail: teacher.email,
          institutionId: (teacher.hasInstitution && teacher.isInstitutionApproved) ? teacher.institutionId : null,
          institutionName: (teacher.hasInstitution && teacher.isInstitutionApproved) ? teacher.institutionName : null,
          institutionRole: (teacher.hasInstitution && teacher.isInstitutionApproved) ? 'student' : null,
          institutionStatus: (teacher.hasInstitution && teacher.isInstitutionApproved) ? (teacher.institutionStatus ?? 'approved') : null,
        );
        return {'status': 'linked', 'student': updated};
      }
      return {'status': 'error'};
    }

    // Öğrenci henüz kayıt olmamışsa user_emails'e davet kaydı bırak (kayıt olunca otomatik bağlansın)
    try {
      final emailDocId = cleanEmail.replaceAll('.', '_');
      if (_isInitialized && _firestore != null) {
        await _firestore!.collection('user_emails').doc(emailDocId).set({
          'email': cleanEmail,
          'pendingTeacherId': teacher.id,
          'pendingTeacherName': teacher.fullName,
          'pendingTeacherEmail': teacher.email,
        }, SetOptions(merge: true));
        return {'status': 'invited'};
      }

      final emailUri = Uri.parse(
        '$_restBaseUrl/user_emails/$emailDocId?updateMask.fieldPaths=email&updateMask.fieldPaths=pendingTeacherId&updateMask.fieldPaths=pendingTeacherName&updateMask.fieldPaths=pendingTeacherEmail&key=$_apiKey',
      );
      final resp = await http.patch(
        emailUri,
        headers: await _authHeaders(),
        body: jsonEncode({
          'fields': _toFirestoreRestFields({
            'email': cleanEmail,
            'pendingTeacherId': teacher.id,
            'pendingTeacherName': teacher.fullName,
            'pendingTeacherEmail': teacher.email,
          }),
        }),
      );
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return {'status': 'invited'};
      }
    } catch (e) {
      debugPrint('linkStudentToTeacherByEmail invite hatası: $e');
    }

    return {'status': 'error'};
  }

  /// Öğrenci kayıt olurken kendisi için bırakılmış öğretmen daveti var mı kontrol eder
  Future<Map<String, String>?> checkPendingTeacherInvite(String email) async {
    final cleanEmail = email.toLowerCase().trim();
    if (cleanEmail.isEmpty) return null;
    final emailDocId = cleanEmail.replaceAll('.', '_');

    try {
      if (_isInitialized && _firestore != null) {
        final doc = await _firestore!.collection('user_emails').doc(emailDocId).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          final tId = data['pendingTeacherId'] as String?;
          if (tId != null && tId.isNotEmpty) {
            return {
              'teacherId': tId,
              'teacherName': data['pendingTeacherName'] as String? ?? 'Öğretmen',
              'teacherEmail': data['pendingTeacherEmail'] as String? ?? '',
            };
          }
        }
      }

      final uri = Uri.parse('$_restBaseUrl/user_emails/$emailDocId?key=$_apiKey');
      final resp = await http.get(uri, headers: await _authHeaders());
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final flat = _flattenFirestoreFields(data['fields'] as Map<String, dynamic>? ?? {});
        final tId = flat['pendingTeacherId'] as String?;
        if (tId != null && tId.isNotEmpty) {
          return {
            'teacherId': tId,
            'teacherName': flat['pendingTeacherName'] as String? ?? 'Öğretmen',
            'teacherEmail': flat['pendingTeacherEmail'] as String? ?? '',
          };
        }
      }
    } catch (e) {
      debugPrint('checkPendingTeacherInvite hatası: $e');
    }
    return null;
  }

  /// Öğrenciyi öğretmenden (ve bağlıysa kurumdan) ayırır
  Future<bool> unlinkStudentFromTeacher(String studentId, {String? institutionId}) async {
    final ok = await _patchUserFields(studentId, {
      'teacherId': '',
      'teacherName': '',
      'teacherEmail': '',
      'institutionId': '',
      'institutionName': '',
      'institutionRole': '',
      'institutionStatus': '',
      'institutionLogoBase64': '',
    });
    if (ok && institutionId != null && institutionId.isNotEmpty) {
      syncInstitutionMembersAndStudents(institutionId);
    }
    return ok;
  }

  /// Öğrenciye öğretmeni bağlar (Koç Kodu ile)
  Future<bool> assignTeacherToStudent({
    required String studentId,
    required UserProfileModel teacher,
  }) async {
    final ok = await _patchUserFields(studentId, {
      'teacherId': teacher.id,
      'teacherName': teacher.fullName,
      'teacherEmail': teacher.email,
      if (teacher.hasInstitution && teacher.isInstitutionApproved) ...{
        'institutionId': teacher.institutionId,
        'institutionName': teacher.institutionName,
        'institutionRole': 'student',
        'institutionStatus': teacher.institutionStatus ?? 'approved',
      },
    });
    if (ok && teacher.hasInstitution && teacher.isInstitutionApproved) {
      syncInstitutionMembersAndStudents(teacher.institutionId!);
    }
    return ok;
  }

  // --- ÖDEV SİSTEMİ ---

  /// Öğrencinin en güncel ödev listesini buluttan okur
  Future<List<AssignmentModel>> fetchStudentAssignments(String studentId) async {
    final cloud = await fetchCloudUserData(studentId);
    if (cloud != null) {
      final raw = cloud['assignmentsJson'] as String?;
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            return decoded
                .whereType<Map<String, dynamic>>()
                .map((e) => AssignmentModel.fromJson(e))
                .toList();
          }
        } catch (_) {}
      }
    }
    return [];
  }

  /// Öğrenciye yeni ödev ekler (Mevcut ödevleri koruyarak üstüne ekler)
  Future<List<AssignmentModel>?> addStudentAssignment({
    required String studentId,
    required AssignmentModel assignment,
  }) async {
    final current = await fetchStudentAssignments(studentId);
    final updated = [assignment, ...current];
    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());
    final ok = await _patchUserFields(studentId, {'assignmentsJson': jsonStr});
    return ok ? updated : null;
  }

  /// Öğrencinin ödevini tamamlandı / bekliyor olarak işaretler
  Future<List<AssignmentModel>?> toggleStudentAssignment({
    required String studentId,
    required String assignmentId,
  }) async {
    final current = await fetchStudentAssignments(studentId);
    final updated = current.map((a) {
      if (a.id == assignmentId) {
        final nextState = !a.isCompleted;
        return a.copyWith(
          isCompleted: nextState,
          completedAt: nextState ? DateTime.now() : null,
        );
      }
      return a;
    }).toList();

    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());
    final ok = await _patchUserFields(studentId, {'assignmentsJson': jsonStr});
    return ok ? updated : null;
  }

  /// Öğrencinin ödevini siler
  Future<List<AssignmentModel>?> deleteStudentAssignment({
    required String studentId,
    required String assignmentId,
  }) async {
    final current = await fetchStudentAssignments(studentId);
    final updated = current.where((a) => a.id != assignmentId).toList();
    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());
    final ok = await _patchUserFields(studentId, {'assignmentsJson': jsonStr});
    return ok ? updated : null;
  }

  // --- DENEME SINAVI SİSTEMİ (ÖĞRETMEN & ÖĞRENCİ) ---

  /// Öğrencinin buluttaki deneme sınavlarını okur
  Future<List<MockExamModel>> fetchStudentMockExams(String studentId) async {
    final cloud = await fetchCloudUserData(studentId);
    if (cloud != null) {
      final raw = cloud['mockExamsJson'] as String?;
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            final list = decoded
                .whereType<Map<String, dynamic>>()
                .map((e) => MockExamModel.fromJson(e))
                .toList();
            list.sort((a, b) => b.date.compareTo(a.date));
            return list;
          }
        } catch (e) {
          debugPrint('fetchStudentMockExams hata: $e');
        }
      }
    }
    return [];
  }

  /// Öğrenciye koç veya öğrenci tarafından deneme sınavı ekler ve çalışma özetini günceller
  Future<List<MockExamModel>?> addStudentMockExam({
    required String studentId,
    required MockExamModel exam,
  }) async {
    final current = await fetchStudentMockExams(studentId);
    final updated = [exam, ...current.where((e) => e.id != exam.id)];
    updated.sort((a, b) => b.date.compareTo(a.date));

    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());

    final highestNet = updated.map((e) => e.totalNet).fold(0.0, (a, b) => a > b ? a : b);
    final latestExam = updated.first;

    final cloud = await fetchCloudUserData(studentId);
    StudentStudyStatsModel currentStats = const StudentStudyStatsModel();
    if (cloud != null && cloud['studyStatsJson'] != null) {
      try {
        final dec = jsonDecode(cloud['studyStatsJson'] as String);
        if (dec is Map<String, dynamic>) {
          currentStats = StudentStudyStatsModel.fromJson(dec);
        }
      } catch (_) {}
    }

    final scorePart = latestExam.estimatedScore != null ? ' (~${latestExam.estimatedScore!.toStringAsFixed(1)} Puan)' : '';
    final newActivity = '🎯 Deneme (${latestExam.title}): ${latestExam.totalNet.toStringAsFixed(1)} Net$scorePart';
    final existingActivities = currentStats.recentActivities.where((a) => !a.contains('Deneme (${latestExam.title})')).toList();

    final updatedStats = StudentStudyStatsModel(
      todayStudyMinutes: currentStats.todayStudyMinutes,
      todaySolvedQuestions: currentStats.todaySolvedQuestions,
      todayNetScore: currentStats.todayNetScore,
      totalStudyMinutes: currentStats.totalStudyMinutes,
      totalSolvedQuestions: currentStats.totalSolvedQuestions,
      streakDays: currentStats.streakDays,
      mockExamCount: updated.length,
      latestMockTitle: latestExam.title,
      latestMockNet: latestExam.totalNet,
      highestMockNet: highestNet,
      lastStudiedAt: currentStats.lastStudiedAt ?? DateTime.now(),
      recentActivities: [newActivity, ...existingActivities.take(3)],
    );

    final ok = await _patchUserFields(studentId, {
      'mockExamsJson': jsonStr,
      'studyStatsJson': jsonEncode(updatedStats.toJson()),
    });

    return ok ? updated : null;
  }

  /// Öğrencinin deneme sınavını günceller
  Future<List<MockExamModel>?> updateStudentMockExam({
    required String studentId,
    required MockExamModel exam,
  }) async {
    final current = await fetchStudentMockExams(studentId);
    final updated = current.map((e) => e.id == exam.id ? exam : e).toList();
    updated.sort((a, b) => b.date.compareTo(a.date));

    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());

    final highestNet = updated.map((e) => e.totalNet).fold(0.0, (a, b) => a > b ? a : b);
    final latestExam = updated.isNotEmpty ? updated.first : null;

    final cloud = await fetchCloudUserData(studentId);
    StudentStudyStatsModel currentStats = const StudentStudyStatsModel();
    if (cloud != null && cloud['studyStatsJson'] != null) {
      try {
        final dec = jsonDecode(cloud['studyStatsJson'] as String);
        if (dec is Map<String, dynamic>) {
          currentStats = StudentStudyStatsModel.fromJson(dec);
        }
      } catch (_) {}
    }

    final updatedStats = StudentStudyStatsModel(
      todayStudyMinutes: currentStats.todayStudyMinutes,
      todaySolvedQuestions: currentStats.todaySolvedQuestions,
      todayNetScore: currentStats.todayNetScore,
      totalStudyMinutes: currentStats.totalStudyMinutes,
      totalSolvedQuestions: currentStats.totalSolvedQuestions,
      streakDays: currentStats.streakDays,
      mockExamCount: updated.length,
      latestMockTitle: latestExam?.title,
      latestMockNet: latestExam?.totalNet,
      highestMockNet: highestNet,
      lastStudiedAt: currentStats.lastStudiedAt,
      recentActivities: currentStats.recentActivities,
    );

    final ok = await _patchUserFields(studentId, {
      'mockExamsJson': jsonStr,
      'studyStatsJson': jsonEncode(updatedStats.toJson()),
    });

    return ok ? updated : null;
  }

  /// Öğrencinin deneme sınavını siler
  Future<List<MockExamModel>?> deleteStudentMockExam({
    required String studentId,
    required String examId,
  }) async {
    final current = await fetchStudentMockExams(studentId);
    final updated = current.where((e) => e.id != examId).toList();
    updated.sort((a, b) => b.date.compareTo(a.date));

    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());

    final highestNet = updated.map((e) => e.totalNet).fold(0.0, (a, b) => a > b ? a : b);
    final latestExam = updated.isNotEmpty ? updated.first : null;

    final cloud = await fetchCloudUserData(studentId);
    StudentStudyStatsModel currentStats = const StudentStudyStatsModel();
    if (cloud != null && cloud['studyStatsJson'] != null) {
      try {
        final dec = jsonDecode(cloud['studyStatsJson'] as String);
        if (dec is Map<String, dynamic>) {
          currentStats = StudentStudyStatsModel.fromJson(dec);
        }
      } catch (_) {}
    }

    final updatedStats = StudentStudyStatsModel(
      todayStudyMinutes: currentStats.todayStudyMinutes,
      todaySolvedQuestions: currentStats.todaySolvedQuestions,
      todayNetScore: currentStats.todayNetScore,
      totalStudyMinutes: currentStats.totalStudyMinutes,
      totalSolvedQuestions: currentStats.totalSolvedQuestions,
      streakDays: currentStats.streakDays,
      mockExamCount: updated.length,
      latestMockTitle: latestExam?.title,
      latestMockNet: latestExam?.totalNet,
      highestMockNet: highestNet,
      lastStudiedAt: currentStats.lastStudiedAt,
      recentActivities: currentStats.recentActivities,
    );

    final ok = await _patchUserFields(studentId, {
      'mockExamsJson': jsonStr,
      'studyStatsJson': jsonEncode(updatedStats.toJson()),
    });

    return ok ? updated : null;
  }

  /// Öğrencinin tüm yerel denemelerini buluta toplu senkronize eder
  Future<bool> syncStudentMockExams(String studentId, List<MockExamModel> exams) async {
    final sorted = List<MockExamModel>.from(exams);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    final jsonStr = jsonEncode(sorted.map((e) => e.toJson()).toList());
    return _patchUserFields(studentId, {'mockExamsJson': jsonStr});
  }

  /// Öğrencinin soru çözümlerini buluta senkronize eder (Son 1000 kayıt)
  Future<bool> syncStudentQuestionLogs(String studentId, List<QuestionLogModel> logs) async {
    final sorted = List<QuestionLogModel>.from(logs);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    final payload = sorted.take(1000).map((e) => e.toJson()).toList();
    final jsonStr = jsonEncode(payload);
    return _patchUserFields(studentId, {'questionLogsJson': jsonStr});
  }

  /// Öğrencinin çalışma seanslarını (kronometre/pomodoro) buluta senkronize eder (Son 1000 seans)
  Future<bool> syncStudentStudySessions(String studentId, List<StudySessionModel> sessions) async {
    final sorted = List<StudySessionModel>.from(sessions);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    final payload = sorted.take(1000).map((e) => e.toJson()).toList();
    final jsonStr = jsonEncode(payload);
    return _patchUserFields(studentId, {'studySessionsJson': jsonStr});
  }

  /// Öğrencinin haftalık çalışma programını buluttan okur
  Future<List<ScheduleItemModel>> fetchStudentScheduleItems(String studentId) async {
    final cloud = await fetchCloudUserData(studentId);
    if (cloud != null) {
      final raw = cloud['scheduleItemsJson'] as String?;
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            return decoded
                .whereType<Map<String, dynamic>>()
                .map((e) => ScheduleItemModel.fromJson(e))
                .toList();
          }
        } catch (_) {}
      }
    }
    return [];
  }

  /// Öğrencinin haftalık çalışma programını buluta senkronize eder
  Future<bool> syncStudentScheduleItems(String studentId, List<ScheduleItemModel> items) async {
    final payload = items.map((e) => e.toJson()).toList();
    final jsonStr = jsonEncode(payload);
    return _patchUserFields(studentId, {'scheduleItemsJson': jsonStr});
  }

  /// Öğretmen tarafından öğrencinin haftalık ders programına yeni bir madde ekler
  Future<List<ScheduleItemModel>?> addStudentScheduleItem({
    required String studentId,
    required ScheduleItemModel item,
  }) async {
    final current = await fetchStudentScheduleItems(studentId);
    final updated = [...current, item];
    final ok = await syncStudentScheduleItems(studentId, updated);
    return ok ? updated : null;
  }

  /// Öğretmen tarafından öğrencinin haftalık ders programından bir maddeyi siler
  Future<List<ScheduleItemModel>?> deleteStudentScheduleItem({
    required String studentId,
    required String itemId,
  }) async {
    final current = await fetchStudentScheduleItems(studentId);
    final updated = current.where((i) => i.id != itemId).toList();
    final ok = await syncStudentScheduleItems(studentId, updated);
    return ok ? updated : null;
  }

  // --- MESAJLAŞMA SİSTEMİ ---

  /// Öğrenci ile öğretmen arasındaki mesajları okur
  Future<List<CoachMessageModel>> fetchStudentMessages(String studentId) async {
    final cloud = await fetchCloudUserData(studentId);
    if (cloud != null) {
      final raw = cloud['messagesJson'] as String?;
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            return decoded
                .whereType<Map<String, dynamic>>()
                .map((e) => CoachMessageModel.fromJson(e))
                .toList();
          }
        } catch (_) {}
      }
    }
    return [];
  }

  /// Öğrenciye veya öğretmene mesaj gönderir
  Future<List<CoachMessageModel>?> sendCoachMessage({
    required String studentId,
    required CoachMessageModel message,
  }) async {
    final current = await fetchStudentMessages(studentId);
    final updated = [...current, message];
    // Maksimum son 100 mesajı tut (belge boyutunu makul tutmak için)
    final trimmed = updated.length > 100 ? updated.sublist(updated.length - 100) : updated;
    final jsonStr = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    final ok = await _patchUserFields(studentId, {'messagesJson': jsonStr});
    return ok ? trimmed : null;
  }

  /// Okunmamış mesajları okundu olarak işaretler
  Future<List<CoachMessageModel>?> markMessagesAsRead({
    required String studentId,
    required String readerRole, // 'student' ise teacher mesajlarını okundu yap, 'teacher' ise student mesajlarını
  }) async {
    final current = await fetchStudentMessages(studentId);
    bool changed = false;
    final updated = current.map((m) {
      final shouldMark = (readerRole == 'student' && m.senderRole == 'teacher' && !m.isRead) ||
          (readerRole == 'teacher' && m.senderRole == 'student' && !m.isRead);
      if (shouldMark) {
        changed = true;
        return m.copyWith(isRead: true);
      }
      return m;
    }).toList();

    if (!changed) return current;
    final jsonStr = jsonEncode(updated.map((e) => e.toJson()).toList());
    final ok = await _patchUserFields(studentId, {'messagesJson': jsonStr});
    return ok ? updated : current;
  }

  // --- YÖNETİCİ / PREMİUM / KOÇ NOTU ---

  /// Öğrencinin Premium üyelik durumunu ve bitiş süresini günceller (Admin yetkisi)
  Future<bool> setStudentPremiumStatus({
    required String userId,
    required String email,
    required bool isPremium,
    int durationDays = 60,
    DateTime? customExpiresAt,
  }) async {
    DateTime? expiresAt;
    if (isPremium) {
      expiresAt = customExpiresAt ?? DateTime.now().add(Duration(days: durationDays));
    }

    final plan = isPremium ? 'Premium ($durationDays Gün)' : 'Ücretsiz';
    final payload = <String, dynamic>{
      'isPremium': isPremium,
      'membershipPlan': plan,
      'premiumExpiresAt': expiresAt?.toIso8601String(),
    };

    final ok = await _patchUserFields(userId, payload);

    final cleanEmail = email.toLowerCase().trim();
    if (cleanEmail.isNotEmpty) {
      final docId = cleanEmail.replaceAll('.', '_');
      if (_isInitialized && _firestore != null) {
        try {
          await _firestore!.collection('user_emails').doc(docId).set({
            'isPremium': isPremium,
            'premiumExpiresAt': expiresAt?.toIso8601String(),
          }, SetOptions(merge: true));
        } catch (_) {}
      } else {
        try {
          final emailUri = Uri.parse(
            '$_restBaseUrl/user_emails/$docId?updateMask.fieldPaths=isPremium&updateMask.fieldPaths=premiumExpiresAt&key=$_apiKey',
          );
          await http.patch(
            emailUri,
            headers: await _authHeaders(),
            body: jsonEncode({
              'fields': {
                'isPremium': {'booleanValue': isPremium},
                if (expiresAt != null)
                  'premiumExpiresAt': {'stringValue': expiresAt.toIso8601String()},
              }
            }),
          );
        } catch (_) {}
      }
    }
    return ok;
  }

  /// Öğrenciye özel koçluk notunu / tavsiyesini kaydeder
  Future<bool> setStudentCoachNote({
    required String userId,
    required String email,
    required String coachNote,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    return _patchUserFields(userId, {
      'coachNote': coachNote,
      'coachNoteUpdatedAt': nowIso,
    });
  }

  /// Firebase Auth ile e-posta ve şifre doğrular ve başarılıysa oturum açar.
  /// Oturum açılınca veritabanı istekleri bu kullanıcının kimliğiyle gider.
  Future<AuthVerifyResult> verifyPasswordWithFirebaseAuth({
    required String email,
    required String password,
  }) async {
    await whenReady.timeout(const Duration(seconds: 8), onTimeout: () {});
    final auth = _auth;
    if (auth == null) return AuthVerifyResult.networkError;
    try {
      await auth
          .signInWithEmailAndPassword(email: email.trim().toLowerCase(), password: password)
          .timeout(const Duration(seconds: 15));
      return AuthVerifyResult.valid;
    } on fb_auth.FirebaseAuthException catch (e) {
      debugPrint('signInWithEmailAndPassword hatası: ${e.code}');
      switch (e.code) {
        case 'user-not-found':
          return AuthVerifyResult.userNotFound;
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-login-credentials':
        case 'invalid-email':
        case 'user-disabled':
        case 'too-many-requests':
          return AuthVerifyResult.wrongPassword;
        default:
          return AuthVerifyResult.networkError;
      }
    } catch (e) {
      debugPrint('verifyPasswordWithFirebaseAuth hatası: $e');
      return AuthVerifyResult.networkError;
    }
  }

  /// Son başarısız sosyal giriş denemesinde Firebase'in döndürdüğü hata kodu
  String? lastIdpError;

  /// Google / Apple ID token'ı ile Firebase Authentication oturumu açar.
  /// Başarılıysa sağlayıcının onayladığı e-posta ve oturum bilgileri döner.
  Future<IdpSignInResult?> signInWithIdpToken({
    required String providerId,
    required String idToken,
    String? rawNonce,
  }) async {
    lastIdpError = null;
    await whenReady.timeout(const Duration(seconds: 8), onTimeout: () {});
    final auth = _auth;
    if (auth == null) {
      lastIdpError = 'FIREBASE_NOT_READY';
      return null;
    }
    try {
      final fb_auth.AuthCredential credential = providerId == 'apple.com'
          ? fb_auth.OAuthProvider('apple.com').credential(idToken: idToken, rawNonce: rawNonce)
          : fb_auth.GoogleAuthProvider.credential(idToken: idToken);

      final result = await auth.signInWithCredential(credential).timeout(const Duration(seconds: 20));
      final user = result.user;
      final email = (user?.email ?? '').trim().toLowerCase();

      // Sağlayıcının onaylamadığı e-posta ile hesaba bağlanma
      // (Apple e-postaları her zaman Apple tarafından doğrulanmıştır.)
      if (user == null || email.isEmpty || (providerId == 'google.com' && !user.emailVerified)) {
        lastIdpError = 'EMAIL_MISSING_OR_UNVERIFIED';
        await auth.signOut();
        return null;
      }

      return IdpSignInResult(
        email: email,
        localId: user.uid,
        idToken: await user.getIdToken() ?? '',
        refreshToken: user.refreshToken ?? '',
        displayName: user.displayName,
        isNewUser: result.additionalUserInfo?.isNewUser ?? false,
      );
    } on fb_auth.FirebaseAuthException catch (e) {
      lastIdpError = '${e.code}${e.message != null ? ' - ${e.message}' : ''}';
      debugPrint('signInWithCredential hatası: $lastIdpError');
      return null;
    } catch (e) {
      lastIdpError = e.toString();
      debugPrint('signInWithIdpToken hatası: $e');
      return null;
    }
  }

  /// E-posta/şifre ile Firebase Auth hesabı açar ve oturumu başlatır.
  /// Başarılıysa null, değilse Firebase hata kodunu döner
  /// (ör. 'email-already-in-use', 'weak-password', 'network-request-failed').
  Future<String?> createAuthAccount({
    required String email,
    required String password,
  }) async {
    await whenReady.timeout(const Duration(seconds: 8), onTimeout: () {});
    final auth = _auth;
    if (auth == null) return 'network-request-failed';
    try {
      await auth
          .createUserWithEmailAndPassword(email: email.trim().toLowerCase(), password: password)
          .timeout(const Duration(seconds: 15));
      return null;
    } on fb_auth.FirebaseAuthException catch (e) {
      debugPrint('createUserWithEmailAndPassword hatası: ${e.code}');
      return e.code;
    } catch (e) {
      debugPrint('createAuthAccount hatası: $e');
      return 'network-request-failed';
    }
  }

  /// Eski (legacy) Firestore hesabını Firebase Auth'a kaydeder ve oturum açar
  Future<bool> registerFirebaseAuthAccount({
    required String email,
    required String password,
  }) async {
    return await createAuthAccount(email: email, password: password) == null;
  }

  /// Şifresi hiç tanımlanmamış hesaplar için (ör. eski Google/Apple girişiyle açılmış):
  /// rastgele bir şifreyle Firebase Auth kaydı oluşturur (veya mevcut kaydı kullanır) ve
  /// e-posta adresine şifre belirleme bağlantısı gönderir. Böylece şifreyi sadece
  /// e-postanın gerçek sahibi belirleyebilir. Başarılıysa null döner.
  /// Not: Bu cihazda o hesapla oturum AÇILMAZ (REST ile yapılır).
  Future<String?> sendPasswordSetupEmail(String email) async {
    final rnd = Random.secure();
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789!@#%';
    final randomPassword = List.generate(32, (_) => chars[rnd.nextInt(chars.length)]).join();
    try {
      final signUpUri = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$_apiKey');
      await http.post(
        signUpUri,
        headers: _jsonHeaders,
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'password': randomPassword,
          'returnSecureToken': false,
        }),
      ).timeout(const Duration(seconds: 10));
    } catch (_) {}
    return sendPasswordResetEmail(email);
  }

  /// Firebase Auth üzerinden şifre sıfırlama e-postası gönderir
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      final oobUri = Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode?key=$_apiKey');
      final resp = await http.post(
        oobUri,
        headers: _jsonHeaders,
        body: jsonEncode({
          'requestType': 'PASSWORD_RESET',
          'email': email.trim(),
        }),
      ).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        return null;
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final err = (data['error']?['message'] ?? '').toString();
      if (err.contains('EMAIL_NOT_FOUND')) {
        return 'Bu e-posta adresi ile kayıtlı bir şifre hesabı bulunamadı.';
      }
      return 'Şifre sıfırlama bağlantısı gönderilemedi ($err).';
    } catch (e) {
      return 'Bağlantı hatası: Lütfen internetinizi kontrol edin.';
    }
  }

  /// Oturum açmış kullanıcıya e-posta doğrulama bağlantısı gönderir.
  /// (Eskiden şifre bilinmiyorsa sabit bir şifreyle hesap açılıyordu; bu güvenlik
  /// açığıydı ve kaldırıldı.)
  Future<bool> sendVerificationEmail({required String email}) async {
    try {
      final user = _auth?.currentUser;
      if (user == null) return false;
      if ((user.email ?? '').trim().toLowerCase() != email.trim().toLowerCase()) return false;
      if (user.emailVerified) return true;
      await user.sendEmailVerification();
      return true;
    } catch (e) {
      debugPrint('sendVerificationEmail hatası: $e');
    }
    return false;
  }

  /// Oturum açmış kullanıcının e-postasını onaylayıp onaylamadığını kontrol eder
  Future<bool> checkEmailVerified({required String email}) async {
    try {
      final user = _auth?.currentUser;
      if (user == null) return false;
      if ((user.email ?? '').trim().toLowerCase() != email.trim().toLowerCase()) return false;
      await user.reload();
      return _auth?.currentUser?.emailVerified ?? false;
    } catch (e) {
      debugPrint('checkEmailVerified hatası: $e');
    }
    return false;
  }

  /// Firebase Auth oturumunu kapatır
  Future<void> signOutAuth() async {
    try {
      await _auth?.signOut();
    } catch (e) {
      debugPrint('signOut hatası: $e');
    }
  }

  /// Oturumdaki Firebase Auth hesabını kalıcı olarak siler (hesap silme için)
  Future<void> deleteCurrentAuthAccount() async {
    try {
      await _auth?.currentUser?.delete();
    } catch (e) {
      // Uzun süredir oturum açıksa Firebase yeniden giriş ister; veri yine de silinmiştir.
      debugPrint('Auth hesabı silinemedi: $e');
    }
  }

  /// Eski sürümdeki "doğrulama e-postası gönder" butonu, şifresi olmayan hesaplar için
  /// herkesin bilebileceği sabit bir şifreyle Firebase hesabı açıyordu. Oturum açan
  /// kullanıcının hesabında bu şifre hâlâ geçerliyse rastgele bir şifreyle değiştirir.
  /// Her hesap için cihazda bir kez kontrol edilir.
  static const String _legacyDefaultPassword = 'S1navKocum2026!';

  Future<void> closeLegacyDefaultPassword() async {
    final user = _auth?.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) return;
    if (!user.providerData.any((p) => p.providerId == 'password')) return;
    final flagKey = 'legacy_pw_checked_${user.uid}';
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(flagKey) == true) return;
      try {
        await user.reauthenticateWithCredential(
          fb_auth.EmailAuthProvider.credential(email: email, password: _legacyDefaultPassword),
        );
      } on fb_auth.FirebaseAuthException catch (e) {
        if (e.code == 'network-request-failed' || e.code == 'too-many-requests') return;
        // Varsayılan şifre geçerli değil: hesap güvende
        await prefs.setBool(flagKey, true);
        return;
      }
      final rnd = Random.secure();
      const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789!@#%';
      await user.updatePassword(List.generate(32, (_) => chars[rnd.nextInt(chars.length)]).join());
      await prefs.setBool(flagKey, true);
      debugPrint('Eski varsayılan şifre kapatıldı.');
    } catch (e) {
      debugPrint('closeLegacyDefaultPassword hatası: $e');
    }
  }

  /// Kullanıcı belgesine bu Firebase Auth kimliğini yazar. Veritabanı kuralları
  /// belgenin sahibini bu alanla tanır.
  Future<bool> linkAuthUid(String userId) async {
    final uid = currentAuthUid;
    if (uid == null || userId.isEmpty) return false;
    return _patchUserFields(userId, {'authUid': uid});
  }

  /// Firestore REST API JSON formatını standart Dart Map'e dönüştürür
  static Map<String, dynamic> _flattenFirestoreFields(Map<String, dynamic> fields) {
    final result = <String, dynamic>{};
    fields.forEach((key, val) {
      if (val is Map) {
        if (val.containsKey('stringValue')) {
          result[key] = val['stringValue'];
        } else if (val.containsKey('booleanValue')) {
          result[key] = val['booleanValue'];
        } else if (val.containsKey('integerValue')) {
          result[key] = int.tryParse(val['integerValue'].toString()) ?? 0;
        } else if (val.containsKey('doubleValue')) {
          result[key] = (val['doubleValue'] as num).toDouble();
        } else if (val.containsKey('timestampValue')) {
          result[key] = val['timestampValue'];
        } else if (val.containsKey('arrayValue')) {
          final arr = val['arrayValue'] as Map?;
          final vals = arr?['values'] as List? ?? [];
          result[key] = vals.map((item) {
            if (item is Map) {
              if (item.containsKey('stringValue')) return item['stringValue'];
              if (item.containsKey('integerValue')) return int.tryParse(item['integerValue'].toString()) ?? 0;
            }
            return item.toString();
          }).toList();
        }
      } else {
        result[key] = val;
      }
    });
    return result;
  }

  /// Kullanıcının bugün destek/görüş mesajı gönderip gönderemeyeceğini kontrol eder (Günde max 1 mesaj spam koruması)
  Future<bool> canUserSendSupportFeedback(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final lastUserDate = prefs.getString('last_support_date_$userId');
      final lastGlobalDate = prefs.getString('last_support_date_global');

      if (lastUserDate == today || lastGlobalDate == today) {
        return false;
      }
    } catch (e) {
      debugPrint('canUserSendSupportFeedback hata: $e');
    }
    return true;
  }

  /// Öğrencinin / kullanıcının destek ve görüş mesajını Firebase Firestore 'support_messages' koleksiyonuna kaydeder
  /// ve arka planda sinavkocumapp@gmail.com adresine otomatik e-posta gönderir
  Future<bool> sendSupportFeedback({
    required String userId,
    required String userName,
    required String userEmail,
    required String userRole,
    required String targetExam,
    required String category,
    required String message,
  }) async {
    // 0. Günlük spam koruma kontrolü (Günde max 1 mesaj)
    final allowed = await canUserSendSupportFeedback(userId);
    if (!allowed) {
      debugPrint('AppFirebaseService: Günlük 1 mesaj limiti aşıldı ($userId).');
      return false;
    }

    final messageId = 'feedback_${DateTime.now().millisecondsSinceEpoch}';
    final nowStr = DateTime.now().toIso8601String();
    final today = nowStr.substring(0, 10);

    final docData = <String, dynamic>{
      'id': messageId,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userRole': userRole,
      'targetExam': targetExam,
      'category': category,
      'message': message,
      'targetEmail': 'sinavkocumapp@gmail.com',
      'createdAt': nowStr,
      'platform': kIsWeb ? 'web' : 'mobile',
      'status': 'new',
    };

    bool savedToFirestore = false;

    if (_isInitialized && _firestore != null) {
      try {
        final sdkData = Map<String, dynamic>.from(docData);
        sdkData['serverTimestamp'] = FieldValue.serverTimestamp();
        await _firestore!.collection('support_messages').doc(messageId).set(sdkData);
        debugPrint('AppFirebaseService: Destek mesajı Firestore SDK ile kaydedildi.');
        savedToFirestore = true;
      } catch (e) {
        debugPrint('sendSupportFeedback SDK hatası: $e');
      }
    }

    if (!savedToFirestore) {
      try {
        final docUri = Uri.parse('$_restBaseUrl/support_messages/$messageId?key=$_apiKey');
        final restFields = _toFirestoreRestFields(docData);
        final resp = await http.patch(
          docUri,
          headers: await _authHeaders(),
          body: jsonEncode({'fields': restFields}),
        );
        if (resp.statusCode == 200 || resp.statusCode == 201) {
          debugPrint('AppFirebaseService: Destek mesajı REST API ile kaydedildi.');
          savedToFirestore = true;
        }
      } catch (e) {
        debugPrint('sendSupportFeedback REST hatası: $e');
      }
    }

    // 2. FormSubmit üzerinden sinavkocumapp@gmail.com adresine arka planda otomatik e-posta tetikleme
    try {
      final emailFields = <String, String>{
        '_subject': '[Sınav Koçun Destek] $category - $userName (${targetExam.isNotEmpty ? targetExam : "Genel"})',
        '_captcha': 'false',
        '_template': 'table',
        'name': userName.isNotEmpty ? userName : 'Kullanıcı',
        'email': userEmail.isNotEmpty ? userEmail : 'kullanici@sinavkocum.app',
        'kullanici': userName,
        'iletisim_epostasi': userEmail,
        'hedef_sinav': targetExam,
        'kategori': category,
        'rol': userRole == 'teacher' ? 'Öğretmen / Koç' : 'Öğrenci',
        'mesaj': message,
        'tarih': DateTime.now().toString().split('.')[0],
      };

      // A) Cross-Origin Form Submit (Web iframe DOM submit & IO)
      FormSubmitHelper.submit(
        actionUrl: 'https://formsubmit.co/sinavkocumapp@gmail.com',
        fields: emailFields,
      );

      // B) İkinci kanal olarak urlencoded HTTP POST (Mobile/Desktop için)
      if (!kIsWeb) {
        http.post(
          Uri.parse('https://formsubmit.co/sinavkocumapp@gmail.com'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          },
          body: emailFields,
        ).catchError((_) => http.Response('', 500));
      }

      debugPrint('sendSupportFeedback FormSubmit tetiklendi.');
    } catch (e) {
      debugPrint('sendSupportFeedback FormSubmit çağrı hatası: $e');
    }

    // 3. Günlük mesaj gönderim tarihini yerel hafızaya kaydet
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_support_date_$userId', today);
      await prefs.setString('last_support_date_global', today);
    } catch (_) {}

    return savedToFirestore;
  }

  /// Tüm destek ve geri bildirim mesajlarını çeker (Yönetici & Koç paneli için)
  Future<List<Map<String, dynamic>>> fetchAllSupportMessages() async {
    final List<Map<String, dynamic>> messages = [];
    if (_isInitialized && _firestore != null) {
      try {
        final snap = await _firestore!.collection('support_messages').get();
        for (final doc in snap.docs) {
          messages.add(doc.data());
        }
        if (messages.isNotEmpty) {
          messages.sort((a, b) => (b['createdAt'] ?? '').toString().compareTo((a['createdAt'] ?? '').toString()));
          return messages;
        }
      } catch (e) {
        debugPrint('fetchAllSupportMessages SDK hatası: $e');
      }
    }

    try {
      final uri = Uri.parse('$_restBaseUrl/support_messages?pageSize=100&key=$_apiKey');
      final resp = await http.get(uri, headers: await _authHeaders());
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final docs = data['documents'] as List? ?? [];
        for (final doc in docs) {
          if (doc is Map && doc.containsKey('fields')) {
            final flat = _flattenFirestoreFields(doc['fields'] as Map<String, dynamic>);
            messages.add(flat);
          }
        }
      }
    } catch (e) {
      debugPrint('fetchAllSupportMessages REST hatası: $e');
    }

    messages.sort((a, b) => (b['createdAt'] ?? '').toString().compareTo((a['createdAt'] ?? '').toString()));
    return messages;
  }

  /// Dart Map'i Firestore REST API formatına dönüştürür
  static Map<String, dynamic> _toFirestoreRestFields(Map<String, dynamic> data) {
    final fields = <String, dynamic>{};
    data.forEach((key, val) {
      if (val is String) {
        fields[key] = {'stringValue': val};
      } else if (val is bool) {
        fields[key] = {'booleanValue': val};
      } else if (val is int) {
        fields[key] = {'integerValue': val.toString()};
      } else if (val is double) {
        fields[key] = {'doubleValue': val};
      } else if (val is List) {
        fields[key] = {
          'arrayValue': {
            'values': val
                .map((item) => {'stringValue': item.toString()})
                .toList(),
          }
        };
      }
    });
    return fields;
  }

  // ==========================================
  // KURUM / ORGANİZASYON YÖNETİMİ (B2B SaaS)
  // ==========================================

  /// Yeni kurum başvurusu oluşturur (Varsayılan olarak 'pending' / onay bekliyor)
  Future<Map<String, dynamic>> createInstitutionRequest({
    required String name,
    required UserProfileModel ownerCoach,
    String? logoBase64,
    String? city,
    String? phone,
    String? description,
  }) async {
    final rand = Random();
    final code = 'KRM-${100000 + rand.nextInt(900000)}';
    final instId = 'inst_${DateTime.now().millisecondsSinceEpoch}_${rand.nextInt(1000)}';

    final inst = InstitutionModel(
      id: instId,
      name: name.trim(),
      code: code,
      ownerCoachId: ownerCoach.id,
      ownerCoachName: ownerCoach.fullName,
      ownerCoachEmail: ownerCoach.email,
      status: 'pending', // Süper yönetici onayı gerektirir
      logoBase64: logoBase64,
      city: city?.trim(),
      phone: phone?.trim(),
      description: description?.trim(),
      createdAt: DateTime.now(),
      coachIds: [ownerCoach.id],
      studentIds: const [],
    );

    bool saved = false;
    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('institutions').doc(instId).set(inst.toJson());
        saved = true;
      } catch (e) {
        debugPrint('createInstitutionRequest SDK hatası: $e');
      }
    }

    if (!saved) {
      try {
        final docUri = Uri.parse('$_restBaseUrl/institutions/$instId?key=$_apiKey');
        final restFields = _toFirestoreRestFields(inst.toJson());
        final resp = await http.patch(
          docUri,
          headers: await _authHeaders(),
          body: jsonEncode({'fields': restFields}),
        );
        if (resp.statusCode == 200 || resp.statusCode == 201) {
          saved = true;
        }
      } catch (e) {
        debugPrint('createInstitutionRequest REST hatası: $e');
      }
    }

    if (saved) {
      // Kurucu koçun profilini güncelle
      await _patchUserFields(ownerCoach.id, {
        'institutionId': instId,
        'institutionName': name.trim(),
        'institutionRole': 'owner',
        'institutionStatus': 'pending',
        if (logoBase64 != null) 'institutionLogoBase64': logoBase64,
      });
      return {'success': true, 'institution': inst};
    }
    return {'success': false, 'message': 'Kurum başvurusu sunucuya kaydedilemedi.'};
  }

  /// Tüm kurumları Firestore'dan çeker (Yönetici Paneli için)
  Future<List<InstitutionModel>> fetchAllInstitutions() async {
    final List<InstitutionModel> list = [];
    if (_isInitialized && _firestore != null) {
      try {
        final snap = await _firestore!.collection('institutions').get();
        for (final doc in snap.docs) {
          try {
            list.add(InstitutionModel.fromJson(doc.data(), docId: doc.id));
          } catch (e) {
            debugPrint('fetchAllInstitutions doc parse hatası (${doc.id}): $e');
          }
        }
        if (list.isNotEmpty) {
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        }
      } catch (e) {
        debugPrint('fetchAllInstitutions SDK hatası: $e');
      }
    }

    try {
      final uri = Uri.parse('$_restBaseUrl/institutions?pageSize=200&key=$_apiKey');
      final resp = await http.get(uri, headers: await _authHeaders());
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final docs = data['documents'] as List? ?? [];
        for (final doc in docs) {
          if (doc is Map && doc.containsKey('fields')) {
            try {
              final flat = _flattenFirestoreFields(doc['fields'] as Map<String, dynamic>);
              final docName = doc['name'] as String? ?? '';
              final docId = docName.split('/').last;
              list.add(InstitutionModel.fromJson(flat, docId: docId));
            } catch (e) {
              debugPrint('fetchAllInstitutions REST doc parse hatası: $e');
            }
          }
        }
      }
    } catch (e) {
      debugPrint('fetchAllInstitutions REST hatası: $e');
    }

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Tekil kurum bilgisini getirir
  Future<InstitutionModel?> fetchInstitution(String institutionId) async {
    if (institutionId.isEmpty) return null;
    if (_isInitialized && _firestore != null) {
      try {
        final doc = await _firestore!.collection('institutions').doc(institutionId).get();
        if (doc.exists && doc.data() != null) {
          return InstitutionModel.fromJson(doc.data()!, docId: doc.id);
        }
      } catch (e) {
        debugPrint('fetchInstitution SDK hatası: $e');
      }
    }

    try {
      final uri = Uri.parse('$_restBaseUrl/institutions/$institutionId?key=$_apiKey');
      final resp = await http.get(uri, headers: await _authHeaders());
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final flat = _flattenFirestoreFields(data['fields'] as Map<String, dynamic>? ?? {});
        return InstitutionModel.fromJson(flat, docId: institutionId);
      }
    } catch (e) {
      debugPrint('fetchInstitution REST hatası: $e');
    }
    return null;
  }

  /// Kurum Katılım Koduna (`code`) göre kurumu bulur
  Future<InstitutionModel?> fetchInstitutionByCode(String code) async {
    final candidates = buildCodeCandidates(code, 'KRM');
    if (candidates.isEmpty) return null;
    final normalizedTargets = candidates.map((c) => c.replaceAll('-', '')).toSet();

    if (_isInitialized && _firestore != null) {
      try {
        final snap = await _firestore!
            .collection('institutions')
            .where('code', whereIn: candidates.take(10).toList())
            .limit(1)
            .get();
        if (snap.docs.isNotEmpty) {
          return InstitutionModel.fromJson(
            snap.docs.first.data(),
            docId: snap.docs.first.id,
          );
        }
      } catch (e) {
        debugPrint('fetchInstitutionByCode SDK hatası: $e');
      }
    }

    final all = await fetchAllInstitutions();
    for (final inst in all) {
      final instCode = normalizeMatchCode(inst.code).replaceAll('-', '');
      if (instCode.isNotEmpty && normalizedTargets.contains(instCode)) {
        return inst;
      }
    }
    return null;
  }

  /// Kurum onay durumunu günceller ('approved', 'rejected', 'suspended')
  Future<bool> updateInstitutionStatus({
    required String institutionId,
    required String status,
    String? adminNote,
  }) async {
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return false;

    final updateData = <String, dynamic>{
      'status': status,
      if (status == 'approved') 'approvedAt': DateTime.now().toIso8601String(),
      if (adminNote != null) 'adminNote': adminNote,
    };

    bool saved = false;
    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('institutions').doc(institutionId).update(updateData);
        saved = true;
      } catch (e) {
        debugPrint('updateInstitutionStatus SDK hatası: $e');
      }
    }

    if (!saved) {
      try {
        final fieldMasks = updateData.keys.map((k) => 'updateMask.fieldPaths=$k').join('&');
        final docUri = Uri.parse('$_restBaseUrl/institutions/$institutionId?$fieldMasks&key=$_apiKey');
        final restFields = _toFirestoreRestFields(updateData);
        final resp = await http.patch(
          docUri,
          headers: await _authHeaders(),
          body: jsonEncode({'fields': restFields}),
        );
        if (resp.statusCode == 200 || resp.statusCode == 201) {
          saved = true;
        }
      } catch (e) {
        debugPrint('updateInstitutionStatus REST hatası: $e');
      }
    }

    if (saved) {
      // Kuruma bağlı tüm koçların durumunu da güncelle
      for (final coachId in inst.coachIds) {
        await _patchUserFields(coachId, {
          'institutionStatus': status,
          if (inst.logoBase64 != null) 'institutionLogoBase64': inst.logoBase64,
        });
      }
    }
    return saved;
  }

  /// Kurum Kurucusunu Değiştirir (Süper Yönetici Yetkisi)
  Future<bool> updateInstitutionOwner({
    required String institutionId,
    required UserProfileModel newOwnerCoach,
  }) async {
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return false;

    final currentCoachIds = List<String>.from(inst.coachIds);
    if (!currentCoachIds.contains(newOwnerCoach.id)) {
      currentCoachIds.add(newOwnerCoach.id);
    }

    final updateData = <String, dynamic>{
      'ownerCoachId': newOwnerCoach.id,
      'ownerCoachName': newOwnerCoach.fullName,
      'ownerCoachEmail': newOwnerCoach.email,
      'coachIds': currentCoachIds,
    };

    bool saved = false;
    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('institutions').doc(institutionId).update(updateData);
        saved = true;
      } catch (e) {
        debugPrint('updateInstitutionOwner SDK hatası: $e');
      }
    }

    if (!saved) {
      try {
        final docUri = Uri.parse(
          '$_restBaseUrl/institutions/$institutionId?updateMask.fieldPaths=ownerCoachId&updateMask.fieldPaths=ownerCoachName&updateMask.fieldPaths=ownerCoachEmail&updateMask.fieldPaths=coachIds&key=$_apiKey',
        );
        final restFields = _toFirestoreRestFields(updateData);
        final resp = await http.patch(
          docUri,
          headers: await _authHeaders(),
          body: jsonEncode({'fields': restFields}),
        );
        if (resp.statusCode == 200 || resp.statusCode == 201) {
          saved = true;
        }
      } catch (e) {
        debugPrint('updateInstitutionOwner REST hatası: $e');
      }
    }

    if (saved) {
      // Eski kurucu koçun rolünü 'coach' yap
      if (inst.ownerCoachId != newOwnerCoach.id) {
        await _patchUserFields(inst.ownerCoachId, {
          'institutionRole': 'coach',
        });
      }
      // Yeni kurucu koçun rolünü 'owner' yap
      await _patchUserFields(newOwnerCoach.id, {
        'institutionId': institutionId,
        'institutionName': inst.name,
        'institutionRole': 'owner',
        'institutionStatus': inst.status,
        if (inst.logoBase64 != null) 'institutionLogoBase64': inst.logoBase64,
      });
    }
    return saved;
  }

  /// Kurum Bilgilerini Günceller (Ad, Logo, Telefon, Şehir, Açıklama)
  Future<bool> updateInstitutionDetails({
    required String institutionId,
    required Map<String, dynamic> data,
  }) async {
    bool saved = false;
    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('institutions').doc(institutionId).update(data);
        saved = true;
      } catch (e) {
        debugPrint('updateInstitutionDetails SDK hatası: $e');
      }
    }

    if (!saved) {
      try {
        final fieldMasks = data.keys.map((k) => 'updateMask.fieldPaths=$k').join('&');
        final docUri = Uri.parse('$_restBaseUrl/institutions/$institutionId?$fieldMasks&key=$_apiKey');
        final restFields = _toFirestoreRestFields(data);
        final resp = await http.patch(
          docUri,
          headers: await _authHeaders(),
          body: jsonEncode({'fields': restFields}),
        );
        if (resp.statusCode == 200 || resp.statusCode == 201) {
          saved = true;
        }
      } catch (e) {
        debugPrint('updateInstitutionDetails REST hatası: $e');
      }
    }

    if (saved) {
      // Eğer kurum adı veya logo değiştiyse bağlı koçların profillerine de yansıt
      final inst = await fetchInstitution(institutionId);
      if (inst != null) {
        final patchData = <String, dynamic>{};
        if (data.containsKey('name')) patchData['institutionName'] = data['name'];
        if (data.containsKey('logoBase64')) patchData['institutionLogoBase64'] = data['logoBase64'];
        if (patchData.isNotEmpty) {
          for (final coachId in inst.coachIds) {
            await _patchUserFields(coachId, patchData);
          }
        }
      }
    }
    return saved;
  }

  /// Kurumdan bir koçu çıkarır veya koçun kurumdan ayrılmasını sağlar
  Future<bool> leaveInstitution({
    required String institutionId,
    required UserProfileModel coach,
  }) async {
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return false;

    final updatedCoaches = List<String>.from(inst.coachIds)..remove(coach.id);
    await updateInstitutionDetails(
      institutionId: institutionId,
      data: {'coachIds': updatedCoaches},
    );

    // Koçun kurum bilgilerini temizle
    await _patchUserFields(coach.id, {
      'institutionId': '',
      'institutionName': '',
      'institutionRole': '',
      'institutionStatus': '',
      'institutionLogoBase64': '',
    });

    // Kurum üye ve öğrencilerini yeniden senkronize et
    syncInstitutionMembersAndStudents(institutionId);
    return true;
  }

  /// Bir koçun kurum katılım kodu (`KRM-XXXXXX`) ile kuruma katılım isteği göndermesi
  Future<Map<String, dynamic>> joinInstitutionByCode({
    required String code,
    required UserProfileModel coach,
  }) async {
    final inst = await fetchInstitutionByCode(code);
    if (inst == null) {
      return {'success': false, 'message': 'Belirtilen kod ile eşleşen bir kurum bulunamadı.'};
    }

    if (!inst.isApproved) {
      return {
        'success': false,
        'message': 'Bu kurum henüz yönetici onayından geçmemiş veya askıya alınmış.',
      };
    }

    if (inst.ownerCoachId == coach.id) {
      return {'success': false, 'message': 'Zaten bu kurumun kurucususunuz.'};
    }

    if (inst.coachIds.contains(coach.id)) {
      return {'success': false, 'message': 'Zaten bu kurumun onaylı kadrosundasınız.'};
    }

    if (inst.pendingCoachIds.contains(coach.id)) {
      return {'success': false, 'message': 'Bu kuruma katılım talebiniz zaten onay bekliyor.'};
    }

    final updatedPending = List<String>.from(inst.pendingCoachIds);
    if (!updatedPending.contains(coach.id)) {
      updatedPending.add(coach.id);
    }
    await updateInstitutionDetails(
      institutionId: inst.id,
      data: {'pendingCoachIds': updatedPending},
    );

    await _patchUserFields(coach.id, {
      'institutionId': inst.id,
      'institutionName': inst.name,
      'institutionRole': 'coach',
      'institutionStatus': 'pending', // Kurucu onayı bekliyor
      if (inst.logoBase64 != null) 'institutionLogoBase64': inst.logoBase64,
    });

    return {
      'success': true,
      'pending': true,
      'institution': inst,
      'message': 'Katılım talebiniz kurum kurucusuna iletildi. Kurucu onayından sonra kadroya dahil edileceksiniz.',
    };
  }

  /// Yönetici veya Kurum Kurucusu tarafından kuruma doğrudan bir koç ekleme
  Future<bool> addCoachToInstitution({
    required String institutionId,
    required UserProfileModel coach,
  }) async {
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return false;

    final updatedCoaches = List<String>.from(inst.coachIds);
    if (!updatedCoaches.contains(coach.id)) {
      updatedCoaches.add(coach.id);
    }

    await updateInstitutionDetails(
      institutionId: institutionId,
      data: {'coachIds': updatedCoaches},
    );

    await _patchUserFields(coach.id, {
      'institutionId': inst.id,
      'institutionName': inst.name,
      'institutionRole': 'coach',
      'institutionStatus': inst.status,
      if (inst.logoBase64 != null) 'institutionLogoBase64': inst.logoBase64,
    });

    // Koçun tüm öğrencilerini de kuruma bağla
    await syncInstitutionMembersAndStudents(institutionId);
    return true;
  }

  /// Belirli bir koçun bağlı olduğu, kurucusu olduğu veya onay beklediği kurumu bulur
  Future<InstitutionModel?> fetchInstitutionForCoach(String coachId) async {
    if (coachId.isEmpty) return null;
    final all = await fetchAllInstitutions();
    for (final inst in all) {
      if (inst.ownerCoachId == coachId ||
          inst.coachIds.contains(coachId) ||
          inst.pendingCoachIds.contains(coachId)) {
        return inst;
      }
    }
    return null;
  }

  /// Kuruma katılım onayı bekleyen koçların listesini getirir
  Future<List<UserProfileModel>> fetchPendingInstitutionCoaches(String institutionId) async {
    if (institutionId.isEmpty) return [];
    final inst = await fetchInstitution(institutionId);
    if (inst == null || inst.pendingCoachIds.isEmpty) return [];

    final all = await fetchAllUsers();
    final pendingSet = inst.pendingCoachIds.toSet();
    return all.where((u) => u.isTeacher && pendingSet.contains(u.id)).toList();
  }

  /// Kurum Kurucusu: Koçun kuruma katılım isteğini onaylar
  Future<bool> approveCoachJoinRequest({
    required String institutionId,
    required String coachId,
  }) async {
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return false;

    final updatedPending = List<String>.from(inst.pendingCoachIds)..remove(coachId);
    final updatedCoaches = List<String>.from(inst.coachIds);
    if (!updatedCoaches.contains(coachId)) {
      updatedCoaches.add(coachId);
    }

    await updateInstitutionDetails(
      institutionId: institutionId,
      data: {
        'coachIds': updatedCoaches,
        'pendingCoachIds': updatedPending,
      },
    );

    await _patchUserFields(coachId, {
      'institutionId': inst.id,
      'institutionName': inst.name,
      'institutionRole': 'coach',
      'institutionStatus': 'approved',
      if (inst.logoBase64 != null) 'institutionLogoBase64': inst.logoBase64,
    });

    // Koçun altındaki öğrencileri de kurum havuzuna bağla
    await syncInstitutionMembersAndStudents(institutionId);
    return true;
  }

  /// Kurum Kurucusu: Koçun kuruma katılım isteğini reddeder
  Future<bool> rejectCoachJoinRequest({
    required String institutionId,
    required String coachId,
  }) async {
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return false;

    final updatedPending = List<String>.from(inst.pendingCoachIds)..remove(coachId);
    await updateInstitutionDetails(
      institutionId: institutionId,
      data: {'pendingCoachIds': updatedPending},
    );

    await _patchUserFields(coachId, {
      'institutionId': null,
      'institutionName': null,
      'institutionRole': null,
      'institutionStatus': null,
      'institutionLogoBase64': null,
    });

    return true;
  }

  /// Koç: Bekleyen katılım isteğini iptal eder
  Future<bool> cancelCoachJoinRequest({
    required String institutionId,
    required String coachId,
  }) async {
    return rejectCoachJoinRequest(institutionId: institutionId, coachId: coachId);
  }

  /// Kuruma bağlı tüm koçları getirir (institutionId veya kurum coachIds listesi üzerinden)
  Future<List<UserProfileModel>> fetchInstitutionCoaches(String institutionId) async {
    if (institutionId.isEmpty) return [];
    final inst = await fetchInstitution(institutionId);
    final coachIdSet = <String>{};
    if (inst != null) {
      if (inst.ownerCoachId.isNotEmpty) coachIdSet.add(inst.ownerCoachId);
      coachIdSet.addAll(inst.coachIds);
    }
    final all = await fetchAllUsers();
    return all.where((u) {
      if (!u.isTeacher) return false;
      if (u.institutionId == institutionId && u.institutionStatus == 'approved') return true;
      if (coachIdSet.contains(u.id)) return true;
      return false;
    }).toList();
  }

  /// Kurumun koçlarını ve bu koçlara bağlı TÜM öğrencileri kurumla tam senkronize eder.
  /// Öğrencilerin ve koçların profillerine institutionId ve institutionName işler,
  /// Kurum dokümanındaki coachIds ve studentIds listesini tam olarak günceller.
  Future<Map<String, dynamic>> syncInstitutionMembersAndStudents(String institutionId) async {
    if (institutionId.isEmpty) return {'success': false, 'message': 'Geçersiz kurum ID'};
    final inst = await fetchInstitution(institutionId);
    if (inst == null) return {'success': false, 'message': 'Kurum bulunamadı'};

    final allUsers = await fetchAllUsers();

    // 1. Kurumun koçlarını topla
    final coachIdSet = <String>{};
    if (inst.ownerCoachId.isNotEmpty) coachIdSet.add(inst.ownerCoachId);
    coachIdSet.addAll(inst.coachIds);

    for (final u in allUsers) {
      if (u.isTeacher && u.institutionId == inst.id && u.institutionStatus == 'approved') {
        coachIdSet.add(u.id);
      }
    }

    // Koçların profillerini doğrula/güncelle
    for (final coachId in coachIdSet) {
      await _patchUserFields(coachId, {
        'institutionId': inst.id,
        'institutionName': inst.name,
        'institutionRole': coachId == inst.ownerCoachId ? 'owner' : 'coach',
        'institutionStatus': inst.status,
        if (inst.logoBase64 != null) 'institutionLogoBase64': inst.logoBase64,
      });
    }

    // 2. Bu koçlara bağlı TÜM öğrencileri bul
    final studentIdSet = <String>{};
    final List<UserProfileModel> syncedStudents = [];

    for (final u in allUsers) {
      if (u.isTeacher) continue;
      bool belongs = false;
      if (u.institutionId == inst.id) belongs = true;
      if (u.teacherId != null && coachIdSet.contains(u.teacherId)) belongs = true;

      if (belongs) {
        studentIdSet.add(u.id);
        syncedStudents.add(u);

        // Öğrencinin profilini kuruma ve kurum koçlarına bağla
        final patchMap = <String, dynamic>{};
        if (u.institutionId != inst.id || u.institutionName != inst.name) {
          patchMap['institutionId'] = inst.id;
          patchMap['institutionName'] = inst.name;
          patchMap['institutionRole'] = 'student';
          patchMap['institutionStatus'] = inst.status;
        }
        if (u.teacherName == null || u.teacherName!.trim().isEmpty) {
          patchMap['teacherName'] = '${inst.name} Koçluk Kadrosu';
        }
        if (u.teacherId == null || u.teacherId!.trim().isEmpty) {
          patchMap['teacherId'] = inst.ownerCoachId;
        }
        if (patchMap.isNotEmpty) {
          await _patchUserFields(u.id, patchMap);
        }
      }
    }

    // 3. Kurum dokümanını güncelle (coachIds & studentIds)
    await updateInstitutionDetails(
      institutionId: inst.id,
      data: {
        'coachIds': coachIdSet.toList(),
        'studentIds': studentIdSet.toList(),
      },
    );

    return {
      'success': true,
      'coachCount': coachIdSet.length,
      'studentCount': studentIdSet.length,
      'students': syncedStudents,
    };
  }

  /// Kuruma bağlı tüm öğrencileri getirir (Kurumdaki herhangi bir koça bağlı olan veya doğrudan kurum havuzundaki tüm öğrenciler)
  Future<List<UserProfileModel>> fetchInstitutionStudents(String institutionId) async {
    if (institutionId.isEmpty) return [];
    final coaches = await fetchInstitutionCoaches(institutionId);
    final coachIds = coaches.map((c) => c.id).toSet();

    final all = await fetchAllUsers();
    final List<UserProfileModel> matchedStudents = [];
    final List<String> studentIdsToSync = [];

    for (final u in all) {
      if (u.isTeacher) continue;
      if (u.institutionId == institutionId || (u.teacherId != null && coachIds.contains(u.teacherId))) {
        matchedStudents.add(u);
        studentIdsToSync.add(u.id);
        if (u.institutionId != institutionId) {
          _patchUserFields(u.id, {
            'institutionId': institutionId,
            'institutionName': u.institutionName ?? '',
            'institutionRole': 'student',
            'institutionStatus': 'approved',
          });
        }
      }
    }

    if (studentIdsToSync.isNotEmpty) {
      updateInstitutionDetails(
        institutionId: institutionId,
        data: {'studentIds': studentIdsToSync},
      );
    }

    return matchedStudents;
  }

  /// Kurumu ve ilişkili bağları siler (Süper Yönetici)
  Future<bool> deleteInstitution(String institutionId) async {
    final inst = await fetchInstitution(institutionId);
    if (inst != null) {
      for (final coachId in inst.coachIds) {
        await _patchUserFields(coachId, {
          'institutionId': '',
          'institutionName': '',
          'institutionRole': '',
          'institutionStatus': '',
          'institutionLogoBase64': '',
        });
      }
    }

    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('institutions').doc(institutionId).delete();
        return true;
      } catch (e) {
        debugPrint('deleteInstitution SDK hatası: $e');
      }
    }

    try {
      final docUri = Uri.parse('$_restBaseUrl/institutions/$institutionId?key=$_apiKey');
      final resp = await http.delete(docUri, headers: await _authHeaders());
      return resp.statusCode == 200;
    } catch (e) {
      debugPrint('deleteInstitution REST hatası: $e');
    }
    return false;
  }

  /// Kullanıcıyı ve e-posta kaydını Firestore'dan siler (Süper Yönetici)
  Future<bool> deleteUser(String userId, {String? email}) async {
    if (userId.isEmpty) return false;

    // 1. Önce Firestore SDK ile dene
    if (_isInitialized && _firestore != null) {
      try {
        await _firestore!.collection('users').doc(userId).delete();
        if (email != null && email.isNotEmpty) {
          final emailDocId = email.toLowerCase().trim().replaceAll('.', '_');
          try {
            final emailDoc = await _firestore!.collection('user_emails').doc(emailDocId).get();
            if (emailDoc.exists && emailDoc.data()?['userId'] == userId) {
              await _firestore!.collection('user_emails').doc(emailDocId).delete();
            }
          } catch (_) {}
        }
        debugPrint('deleteUser: Kullanıcı SDK ile silindi ($userId)');
        return true;
      } catch (e) {
        debugPrint('deleteUser SDK hatası: $e');
      }
    }

    // 2. REST API ile sil
    try {
      final userUri = Uri.parse('$_restBaseUrl/users/$userId?key=$_apiKey');
      final resp = await http.delete(userUri, headers: await _authHeaders());

      if (email != null && email.isNotEmpty) {
        final emailDocId = email.toLowerCase().trim().replaceAll('.', '_');
        final emailUri = Uri.parse('$_restBaseUrl/user_emails/$emailDocId?key=$_apiKey');
        await http.delete(emailUri, headers: await _authHeaders());
      }

      return resp.statusCode == 200 || resp.statusCode == 404;
    } catch (e) {
      debugPrint('deleteUser REST hatası: $e');
    }
    return false;
  }

  /// Kullanıcının rolünü değiştirir (Öğrenci ⇋ Öğretmen / Koç)
  Future<bool> updateUserRole({
    required String userId,
    required String newRole,
    String? newTeacherCode,
    String? email,
  }) async {
    if (userId.isEmpty) return false;
    final isNowTeacher = newRole == 'teacher';
    final fields = <String, dynamic>{
      'role': newRole,
      'targetExam': isNowTeacher ? 'Öğretmen / Koç' : 'YKS (Sayısal)',
    };
    if (isNowTeacher) {
      fields['teacherCode'] = newTeacherCode ?? 'KOC-${1000 + Random().nextInt(9000)}';
      fields['targetDepartment'] = 'Öğretmen / Eğitim Koçu';
      fields['dailyTargetHours'] = 0;
    } else {
      fields['teacherCode'] = '';
      fields['targetDepartment'] = 'Genel Başarı Hedefi';
      fields['dailyTargetHours'] = 3;
    }

    final ok = await _patchUserFields(userId, fields);
    if (ok && email != null && email.isNotEmpty) {
      final emailDocId = email.toLowerCase().trim().replaceAll('.', '_');
      try {
        if (_isInitialized && _firestore != null) {
          await _firestore!.collection('user_emails').doc(emailDocId).set({
            'role': newRole,
            if (fields.containsKey('teacherCode')) 'teacherCode': fields['teacherCode'],
          }, SetOptions(merge: true));
        } else {
          final uri = Uri.parse(
            '$_restBaseUrl/user_emails/$emailDocId?updateMask.fieldPaths=role&updateMask.fieldPaths=teacherCode&key=$_apiKey',
          );
          await http.patch(
            uri,
            headers: await _authHeaders(),
            body: jsonEncode({
              'fields': {
                'role': {'stringValue': newRole},
                'teacherCode': {'stringValue': fields['teacherCode'] ?? ''},
              },
            }),
          );
        }
      } catch (e) {
        debugPrint('updateUserRole email sync hatası: $e');
      }
    }
    return ok;
  }

  /// Yeni kayıt olan öğrenci veya koçun şehrini canlı Türkiye haritası sayacında +1 artırır
  Future<void> incrementCityMapCounter({
    required String city,
    required String role,
    String targetExam = '',
  }) async {
    final cleanCity = city.trim();
    if (cleanCity.isEmpty) return;
    final cityKey = TurkeyCities.toKey(cleanCity);
    final isTeacher = role == 'teacher';

    try {
      if (_isInitialized && _firestore != null) {
        await _firestore!.collection('public_stats').doc('turkey_map').set({
          'totalStudents': FieldValue.increment(isTeacher ? 0 : 1),
          'totalTeachers': FieldValue.increment(isTeacher ? 1 : 0),
          'lastCity': cleanCity,
          'lastRole': role,
          'lastExam': targetExam,
          'updatedAt': FieldValue.serverTimestamp(),
          'cities': {
            cityKey: {
              'name': cleanCity,
              'students': FieldValue.increment(isTeacher ? 0 : 1),
              'teachers': FieldValue.increment(isTeacher ? 1 : 0),
            },
          },
        }, SetOptions(merge: true));
        return;
      }

      // REST API fallback (Web veya SDK başlatılmamış ortamlar için)
      final docPath = 'projects/$_projectId/databases/(default)/documents/public_stats/turkey_map';
      final commitUri = Uri.parse(
        'https://firestore.googleapis.com/v1/projects/$_projectId/databases/(default)/documents:commit?key=$_apiKey',
      );
      await http.post(
        commitUri,
        headers: await _authHeaders(),
        body: jsonEncode({
          'writes': [
            {
              'update': {
                'name': docPath,
                'fields': {
                  'lastCity': {'stringValue': cleanCity},
                  'lastRole': {'stringValue': role},
                  'lastExam': {'stringValue': targetExam},
                  'cities': {
                    'mapValue': {
                      'fields': {
                        cityKey: {
                          'mapValue': {
                            'fields': {
                              'name': {'stringValue': cleanCity},
                            },
                          },
                        },
                      },
                    },
                  },
                },
              },
              'updateMask': {
                'fieldPaths': [
                  'lastCity',
                  'lastRole',
                  'lastExam',
                  'cities.$cityKey.name',
                ],
              },
            },
            {
              'transform': {
                'document': docPath,
                'fieldTransforms': [
                  {
                    'fieldPath': isTeacher ? 'totalTeachers' : 'totalStudents',
                    'increment': {'integerValue': '1'},
                  },
                  {
                    'fieldPath': isTeacher
                        ? 'cities.$cityKey.teachers'
                        : 'cities.$cityKey.students',
                    'increment': {'integerValue': '1'},
                  },
                  {
                    'fieldPath': 'updatedAt',
                    'setToServerValue': 'REQUEST_TIME',
                  },
                ],
              },
            },
          ],
        }),
      );
    } catch (e) {
      debugPrint('incrementCityMapCounter hatası: $e');
    }
  }
}
