import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/assignment_model.dart';
import '../models/coach_message_model.dart';
import '../models/user_profile_model.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import '../services/target_departments_data.dart';
import '../utils/email_validator.dart';

class UserProvider with ChangeNotifier {
  final StorageService _storage;
  final AppFirebaseService _firebaseService = AppFirebaseService();
  UserProfileModel? _userProfile;

  UserProvider(this._storage) {
    _loadProfile();
  }

  /// Son başarısız e-posta girişinde kullanıcıya gösterilecek özel mesaj (varsa)
  String? lastLoginMessage;

  UserProfileModel? get userProfile => _userProfile;
  bool get isRegistered => _userProfile != null;

  String get displayName => _userProfile?.firstName ?? (isTeacher ? 'Öğretmen' : 'Öğrenci');
  String get fullName => _userProfile?.fullName ?? displayName;
  String get email => _userProfile?.email ?? '';
  String get targetExam => _userProfile?.targetExam ?? 'YKS';
  int get dailyTargetHours => _userProfile?.dailyTargetHours ?? 3;
  String get targetDepartment => _userProfile?.targetDepartment ?? 'Genel Başarı Hedefi';
  double get targetScore => _userProfile?.targetScore ?? 400.0;
  double get targetNet => _userProfile?.targetNet ?? 75.0;
  bool get isPremium => _userProfile?.isPremiumActive ?? false;
  DateTime? get premiumExpiresAt => _userProfile?.premiumExpiresAt;
  int get remainingPremiumDays => _userProfile?.remainingPremiumDays ?? 0;
  bool get isPremiumExpired => _userProfile?.isPremiumExpired ?? false;
  String get membershipPlan => _userProfile?.membershipPlan ?? '2 Ay Hediye Deneme';
  bool get isEmailVerified => _userProfile?.isEmailVerified ?? false;
  String? get coachNote => _userProfile?.coachNote;
  DateTime? get coachNoteUpdatedAt => _userProfile?.coachNoteUpdatedAt;

  // Rol & Öğretmen-Öğrenci Sistemi
  String get role => _userProfile?.role ?? 'student';
  bool get isTeacher => _userProfile?.isTeacher ?? false;
  bool get isStudent => _userProfile?.isStudent ?? true;
  String get teacherSpecialty => _userProfile?.teacherSpecialty ?? 'Öğretmen / Eğitim Koçu';
  String? get teacherCode => _userProfile?.teacherCode;
  String? get teacherId {
    final t = _userProfile?.teacherId;
    return (t != null && t.isNotEmpty) ? t : null;
  }
  String? get teacherName {
    final n = _userProfile?.teacherName;
    return (n != null && n.isNotEmpty) ? n : null;
  }
  String? get teacherEmail {
    final e = _userProfile?.teacherEmail;
    return (e != null && e.isNotEmpty) ? e : null;
  }

  // İlk 2 Ay Hediye Deneme & PRO Erişim
  DateTime get trialEndDate =>
      _userProfile?.effectiveTrialEndDate ?? DateTime.now().add(const Duration(days: 60));
  bool get isInFreeTrial => _userProfile?.isInFreeTrial ?? true;
  int get remainingTrialDays => _userProfile?.remainingTrialDays ?? 60;
  bool get hasProAccess => isAdmin || isPremium || isInFreeTrial;

  // Öğrenci Ödev & Mesaj Getters
  List<AssignmentModel> get studentAssignments => _userProfile?.assignments ?? [];
  int get pendingAssignmentsCount => _userProfile?.pendingAssignmentsCount ?? 0;
  List<CoachMessageModel> get studentMessages => _userProfile?.messages ?? [];
  int get unreadTeacherMessagesCount =>
      studentMessages.where((m) => m.senderRole == 'teacher' && !m.isRead).length;

  // Kurum / Organizasyon Getters
  String? get institutionId => _userProfile?.institutionId;
  String? get institutionName => _userProfile?.institutionName;
  String? get institutionRole => _userProfile?.institutionRole;
  String? get institutionStatus => _userProfile?.institutionStatus;
  String? get institutionLogoBase64 => _userProfile?.institutionLogoBase64;
  bool get hasInstitution => _userProfile?.hasInstitution ?? false;
  bool get isInstitutionApproved => _userProfile?.isInstitutionApproved ?? false;
  bool get isInstitutionOwner => _userProfile?.isInstitutionOwner ?? false;

  static const List<String> _adminEmails = [
    'ibrahimuzumer@hotmail.com',
    'ibrahimuzuner@hotmail.com',
    'ibrahim.uzuner@icloud.com',
    'ibrahimuzuner@icloud.com',
    'fearmynova@hotmail.com',
  ];

  bool get isAdmin {
    final currentEmail = _userProfile?.email.toLowerCase().trim() ?? '';
    return _adminEmails.contains(currentEmail);
  }

  void _loadProfile() {
    _userProfile = _storage.loadUserProfile();

    // Arka planda oturumu doğrula, sonra Firebase'den güncel verileri çek
    if (_userProfile != null) {
      _restoreSession();
    }
  }

  /// Güvenlik güncellemesi nedeniyle oturum kapatıldıysa giriş ekranında gösterilecek mesaj
  String? sessionMessage;

  /// Uygulama açılışında Firebase oturumunu kontrol eder. Veritabanı artık sadece
  /// giriş yapmış kullanıcıya açık olduğu için oturum yoksa yeniden giriş gerekir.
  Future<void> _restoreSession() async {
    final profile = _userProfile;
    if (profile == null) return;
    await _firebaseService.whenReady.timeout(const Duration(seconds: 10), onTimeout: () {});
    if (!_firebaseService.isInitialized) return; // Firebase başlamadı (çevrimdışı): yerel veriyle devam

    final email = profile.email.trim().toLowerCase();
    var authEmail = _firebaseService.currentAuthEmail;
    if (authEmail != null && authEmail != email) {
      await _firebaseService.signOutAuth();
      authEmail = null;
    }

    if (authEmail == null) {
      // Eski sürümden kalan kayıtlı şifreyle bir kez sessizce giriş yap, sonra şifreyi sil
      final legacyPwd = _storage.getLegacyAuthPassword();
      if (legacyPwd != null) {
        var result = await _firebaseService.verifyPasswordWithFirebaseAuth(email: email, password: legacyPwd);
        if (result == AuthVerifyResult.userNotFound &&
            profile.passwordHash == UserProfileModel.hashPassword(email, legacyPwd)) {
          final err = await _firebaseService.createAuthAccount(email: email, password: legacyPwd);
          result = err == null ? AuthVerifyResult.valid : AuthVerifyResult.networkError;
        }
        if (result == AuthVerifyResult.networkError) return; // İnternet yok: sonraki açılışta tekrar dene
        await _storage.clearLegacyAuthPassword();
        if (result == AuthVerifyResult.valid) authEmail = email;
      }
    }

    if (authEmail == null) {
      sessionMessage = 'Güvenlik güncellemesi: Hesabını korumak için lütfen bir kez daha giriş yap. '
          'Verilerin kayboldu değil, giriş yapınca geri gelecek.';
      _userProfile = null;
      await _storage.clearUserProfile();
      notifyListeners();
      return;
    }

    await _afterSignIn();
  }

  /// Her başarılı girişten sonra: belgeyi bu oturuma bağla, eski güvenlik açığını kapat, verileri eşitle
  Future<void> _afterSignIn() async {
    final profile = _userProfile;
    if (profile == null) return;
    sessionMessage = null;
    await _firebaseService.linkAuthUid(profile.id);
    _firebaseService.closeLegacyDefaultPassword();
    await syncCloudUserData();
  }

  Future<void> syncCloudUserData() async {
    try {
      if (_userProfile == null) return;
      final cloudData = await _firebaseService.fetchCloudUserData(_userProfile!.id);
      if (cloudData != null && _userProfile != null) {
        final cloudPremium = cloudData['isPremium'] as bool? ?? _userProfile!.isPremium;
        final cloudPlan = cloudData['membershipPlan'] as String? ?? _userProfile!.membershipPlan;
        final cloudCoachNote = cloudData['coachNote'] as String?;
        final cloudNoteUpdatedStr = cloudData['coachNoteUpdatedAt'] as String?;
        final cloudNoteDate = cloudNoteUpdatedStr != null && cloudNoteUpdatedStr.isNotEmpty
            ? DateTime.tryParse(cloudNoteUpdatedStr)
            : _userProfile!.coachNoteUpdatedAt;

        final cloudRole = cloudData['role'] as String?;
        final cloudTeacherCode = cloudData['teacherCode'] as String?;
        final cloudTeacherId = cloudData['teacherId'] as String?;
        final cloudTeacherName = cloudData['teacherName'] as String?;
        final cloudTeacherEmail = cloudData['teacherEmail'] as String?;
        final cloudTrialStr = cloudData['trialEndsAt'] as String?;
        final cloudTrialDate = cloudTrialStr != null && cloudTrialStr.isNotEmpty
            ? DateTime.tryParse(cloudTrialStr)
            : null;
        final cloudPremiumExpiresStr = cloudData['premiumExpiresAt'] as String?;
        final cloudPremiumExpires = cloudPremiumExpiresStr != null && cloudPremiumExpiresStr.isNotEmpty
            ? DateTime.tryParse(cloudPremiumExpiresStr)
            : null;
        final cloudAssignments = cloudData['assignmentsJson'] as String?;
        final cloudMessages = cloudData['messagesJson'] as String?;
        final cloudMockExams = cloudData['mockExamsJson'] as String?;
        final cloudQuestionLogs = cloudData['questionLogsJson'] as String?;
        final cloudStudySessions = cloudData['studySessionsJson'] as String?;
        final cloudScheduleItems = cloudData['scheduleItemsJson'] as String?;
        final cloudStudyStats = cloudData['studyStatsJson'] as String?;
        final cloudEmailVerified = cloudData['isEmailVerified'] as bool? ?? _userProfile!.isEmailVerified;

        final cloudInstId = cloudData['institutionId'] as String?;
        final cloudInstName = cloudData['institutionName'] as String?;
        final cloudInstRole = cloudData['institutionRole'] as String?;
        final cloudInstStatus = cloudData['institutionStatus'] as String?;
        final cloudInstLogo = cloudData['institutionLogoBase64'] as String?;
        final cloudSchoolName = cloudData['schoolName'] as String?;
        final cloudGradeLevel = cloudData['gradeLevel'] as String?;
        final hasCloudInst = cloudInstId != null && cloudInstId.isNotEmpty;
        final clearInst = cloudData.containsKey('institutionId') && !hasCloudInst;

        _userProfile = _userProfile!.copyWith(
          isPremium: cloudPremium,
          membershipPlan: cloudPlan,
          premiumExpiresAt: cloudPremiumExpires ?? _userProfile!.premiumExpiresAt,
          coachNote: (cloudCoachNote != null && cloudCoachNote.isNotEmpty)
              ? cloudCoachNote
              : _userProfile!.coachNote,
          coachNoteUpdatedAt: cloudNoteDate,
          role: (cloudRole != null && cloudRole.isNotEmpty) ? cloudRole : _userProfile!.role,
          teacherCode: (cloudTeacherCode != null && cloudTeacherCode.isNotEmpty)
              ? cloudTeacherCode
              : _userProfile!.teacherCode,
          teacherId: cloudTeacherId ?? _userProfile!.teacherId,
          teacherName: cloudTeacherName ?? _userProfile!.teacherName,
          teacherEmail: cloudTeacherEmail ?? _userProfile!.teacherEmail,
          trialEndsAt: cloudTrialDate ?? _userProfile!.trialEndsAt,
          assignmentsJson: cloudAssignments ?? _userProfile!.assignmentsJson,
          messagesJson: cloudMessages ?? _userProfile!.messagesJson,
          mockExamsJson: cloudMockExams ?? _userProfile!.mockExamsJson,
          questionLogsJson: cloudQuestionLogs ?? _userProfile!.questionLogsJson,
          studySessionsJson: cloudStudySessions ?? _userProfile!.studySessionsJson,
          scheduleItemsJson: cloudScheduleItems ?? _userProfile!.scheduleItemsJson,
          studyStatsJson: cloudStudyStats ?? _userProfile!.studyStatsJson,
          isEmailVerified: cloudEmailVerified,
          clearInstitution: clearInst,
          institutionId: hasCloudInst ? cloudInstId : (clearInst ? null : _userProfile!.institutionId),
          institutionName: hasCloudInst ? cloudInstName : (clearInst ? null : _userProfile!.institutionName),
          institutionRole: hasCloudInst ? cloudInstRole : (clearInst ? null : _userProfile!.institutionRole),
          institutionStatus: hasCloudInst ? cloudInstStatus : (clearInst ? null : _userProfile!.institutionStatus),
          institutionLogoBase64: hasCloudInst ? cloudInstLogo : (clearInst ? null : _userProfile!.institutionLogoBase64),
          schoolName: (cloudSchoolName != null && cloudSchoolName.isNotEmpty)
              ? cloudSchoolName
              : _userProfile!.schoolName,
          gradeLevel: (cloudGradeLevel != null && cloudGradeLevel.isNotEmpty)
              ? cloudGradeLevel
              : _userProfile!.gradeLevel,
        );

        // Eğer öğretmen ise ve henüz yerel profilde kurum görünmüyorsa sunucuda kurumunu ara
        if (_userProfile!.isTeacher && !_userProfile!.hasInstitution) {
          final foundInst = await _firebaseService.fetchInstitutionForCoach(_userProfile!.id);
          if (foundInst != null) {
            _userProfile = _userProfile!.copyWith(
              institutionId: foundInst.id,
              institutionName: foundInst.name,
              institutionRole: foundInst.ownerCoachId == _userProfile!.id ? 'owner' : 'coach',
              institutionStatus: foundInst.ownerCoachId == _userProfile!.id
                  ? foundInst.status
                  : (foundInst.coachIds.contains(_userProfile!.id) ? 'approved' : 'pending'),
              institutionLogoBase64: foundInst.logoBase64,
            );
          }
        }

        await _storage.saveUserProfile(_userProfile!);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Cloud syncUserData hatası: $e');
    }
  }

  String _generateTeacherCode() {
    final rng = Random();
    final numPart = 1000 + rng.nextInt(9000);
    return 'KOC-$numPart';
  }

  Future<String?> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required DateTime birthDate,
    required String targetExam,
    required int dailyTargetHours,
    String? targetDepartment,
    double? targetScore,
    double? targetNet,
    String? password,
    String role = 'student',
    String? teacherCodeInput,
    String? schoolName,
    String? gradeLevel,
    String? city,
    bool emailVerified = false,
  }) async {
    final now = DateTime.now();
    final cleanEmail = email.trim().toLowerCase();
    if (!EmailValidator.isValid(cleanEmail)) {
      return 'Geçersiz e-posta formatı. Lütfen gerçek bir e-posta adresi girin.';
    }

    // 0. Önce Firebase Authentication hesabı/oturumu (veritabanı sadece giriş yapmış kullanıcıya açık)
    if (password != null && password.isNotEmpty) {
      final authErr = await _firebaseService.createAuthAccount(email: cleanEmail, password: password);
      if (authErr == 'email-already-in-use') {
        return 'Bu e-posta adresi ($cleanEmail) ile zaten kayıtlı bir hesabınız bulunmaktadır.\n\nLütfen "Giriş Yap" sekmesinden e-posta ve şifrenizle giriş yapın. Şifrenizi hatırlamıyorsanız "Şifremi Unuttum" kullanabilirsiniz.';
      }
      if (authErr == 'weak-password') {
        return 'Şifre çok zayıf. Lütfen en az 6 karakterli bir şifre seçin.';
      }
      if (authErr != null) {
        return 'Hesap oluşturulamadı. İnternet bağlantınızı kontrol edip tekrar deneyin. (Kod: $authErr)';
      }
    } else if (_firebaseService.currentAuthEmail != cleanEmail) {
      return 'Oturum doğrulanamadı. Lütfen tekrar giriş yapmayı deneyin.';
    }

    // 1. E-posta adresi sistemde zaten kayıtlı mı kontrol et (Önce yerel, sonra Cloud Firestore)
    UserProfileModel? existing = _storage.findProfileByEmail(cleanEmail);
    if (existing == null) {
      try {
        existing = await _firebaseService.fetchProfileByEmail(cleanEmail);
      } catch (e) {
        debugPrint('registerUser e-posta mevcudiyet kontrolü hatası: $e');
      }
    }

    if (existing != null) {
      // Bu kayıt denemesinde açılan giriş hesabını geri al: eski profil başkasına ait olabilir
      if (password != null && password.isNotEmpty) {
        await _firebaseService.deleteCurrentAuthAccount();
        await _firebaseService.signOutAuth();
      }
      if (existing.role != role) {
        final existingRoleText = existing.isTeacher ? 'Öğretmen / Koç' : 'Öğrenci';
        final attemptedRoleText = role == 'teacher' ? 'Öğretmen / Koç' : 'Öğrenci';
        return 'Bu e-posta adresi ($cleanEmail) ile sistemde zaten bir $existingRoleText hesabı bulunmaktadır.\n\nAynı e-posta adresi ile ikinci bir $attemptedRoleText hesabı açılamaz. Lütfen "Giriş Yap" sekmesinden mevcut hesabınıza giriş yapın.';
      } else {
        return 'Bu e-posta adresi ($cleanEmail) ile zaten kayıtlı bir hesabınız bulunmaktadır.\n\nLütfen "Giriş Yap" sekmesinden e-posta ve şifrenizle giriş yapın.';
      }
    }

    final generatedCode = role == 'teacher' ? _generateTeacherCode() : null;

    String? linkedTeacherId;
    String? linkedTeacherName;
    String? linkedTeacherEmail;

    // Öğrenci olarak kayıt olunuyorsa koç kodu veya bekleyen öğretmen daveti kontrol et
    if (role != 'teacher') {
      if (teacherCodeInput != null && teacherCodeInput.trim().isNotEmpty) {
        final teacher = await _firebaseService.findTeacherByCode(teacherCodeInput.trim());
        if (teacher != null) {
          linkedTeacherId = teacher.id;
          linkedTeacherName = teacher.fullName;
          linkedTeacherEmail = teacher.email;
        }
      }
      if (linkedTeacherId == null) {
        final invite = await _firebaseService.checkPendingTeacherInvite(cleanEmail);
        if (invite != null) {
          linkedTeacherId = invite['teacherId'];
          linkedTeacherName = invite['teacherName'];
          linkedTeacherEmail = invite['teacherEmail'];
        }
      }
    }

    final newProfile = UserProfileModel(
      id: const Uuid().v4(),
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: cleanEmail,
      birthDate: birthDate,
      targetExam: targetExam,
      dailyTargetHours: dailyTargetHours,
      targetDepartment: targetDepartment ?? (role == 'teacher' ? 'Öğretmen / Eğitim Koçu' : 'Genel Başarı Hedefi'),
      targetScore: targetScore ?? 400.0,
      targetNet: targetNet ?? 75.0,
      createdAt: now,
      trialEndsAt: now.add(const Duration(days: 60)),
      isPremium: false,
      membershipPlan: '2 Ay Hediye Deneme',
      isEmailVerified: emailVerified,
      role: role,
      teacherCode: generatedCode,
      teacherId: linkedTeacherId,
      teacherName: linkedTeacherName,
      teacherEmail: linkedTeacherEmail,
      schoolName: schoolName?.trim().isNotEmpty == true ? schoolName!.trim() : null,
      gradeLevel: gradeLevel?.trim().isNotEmpty == true ? gradeLevel!.trim() : null,
      city: city?.trim().isNotEmpty == true ? city!.trim() : null,
      passwordHash: (password != null && password.isNotEmpty)
          ? UserProfileModel.hashPassword(cleanEmail, password)
          : null,
    );

    _userProfile = newProfile;
    await _storage.saveUserProfile(newProfile);
    notifyListeners();

    // Cloud Firestore'a kaydet (Arka planda çalışır, arayüzü bekletmez)
    _firebaseService.syncUserProfile(newProfile, isNewAccount: true).then((success) {
      if (success) {
        debugPrint('Kullanıcı kaydı Firestore\'a aktarıldı: ${newProfile.email} (${newProfile.role})');
      }
    });
    if (newProfile.city != null && newProfile.city!.isNotEmpty) {
      _firebaseService.incrementCityMapCounter(
        city: newProfile.city!,
        role: newProfile.role,
        targetExam: newProfile.targetExam,
      );
    }

    // Resmi e-posta doğrulama linki gönder (oturum zaten açık; şifre saklanmaz)
    if (password != null && password.isNotEmpty) {
      _firebaseService.sendVerificationEmail(email: newProfile.email);
    }
    _firebaseService.closeLegacyDefaultPassword();
    return null;
  }

  /// Öğrenci Koç Kodu ile bir öğretmene bağlanır
  Future<String?> connectWithTeacherCode(String code) async {
    if (_userProfile == null) return 'Oturum bulunamadı.';
    final teacher = await _firebaseService.findTeacherByCode(code);
    if (teacher == null) {
      return 'Bu Koç Kodu ile eşleşen bir öğretmen bulunamadı. Kodu kontrol edin.';
    }
    if (teacher.id == _userProfile!.id) {
      return 'Kendi hesabınızı öğretmen olarak bağlayamazsınız.';
    }

    final ok = await _firebaseService.assignTeacherToStudent(
      studentId: _userProfile!.id,
      teacher: teacher,
    );
    if (!ok) {
      return 'Bağlantı kurulurken bir hata oluştu, lütfen internet bağlantınızı kontrol edin.';
    }

    _userProfile = _userProfile!.copyWith(
      teacherId: teacher.id,
      teacherName: teacher.fullName,
      teacherEmail: teacher.email,
    );
    await _storage.saveUserProfile(_userProfile!);
    notifyListeners();
    return null; // Başarılı
  }

  /// Öğrenci öğretmen (ve varsa kurum) bağlantısını kaldırır
  Future<void> disconnectTeacher() async {
    if (_userProfile == null) return;
    final oldInstId = _userProfile!.institutionId;
    await _firebaseService.unlinkStudentFromTeacher(
      _userProfile!.id,
      institutionId: oldInstId,
    );
    _userProfile = _userProfile!.copyWith(
      clearTeacher: true,
      clearInstitution: true,
    );
    await _storage.saveUserProfile(_userProfile!);
    notifyListeners();
  }

  /// Öğrenci kendisine verilen ödevi tamamlandı olarak işaretler/kaldırır
  Future<AssignmentModel?> toggleMyAssignmentCompleted(String assignmentId) async {
    if (_userProfile == null) return null;
    AssignmentModel? completedAssignment;

    // Yerel optimistik güncelleme
    final current = studentAssignments;
    final optimistic = current.map((a) {
      if (a.id == assignmentId) {
        final next = !a.isCompleted;
        final updated = a.copyWith(
          isCompleted: next,
          completedAt: next ? DateTime.now() : null,
        );
        if (next) {
          completedAssignment = updated;
        }
        return updated;
      }
      return a;
    }).toList();

    _userProfile = _userProfile!.copyWith(
      assignmentsJson: jsonEncode(optimistic.map((e) => e.toJson()).toList()),
    );
    await _storage.saveUserProfile(_userProfile!);
    notifyListeners();

    // Bulut senkronizasyonu
    final cloudUpdated = await _firebaseService.toggleStudentAssignment(
      studentId: _userProfile!.id,
      assignmentId: assignmentId,
    );
    if (cloudUpdated != null && _userProfile != null) {
      _userProfile = _userProfile!.copyWith(
        assignmentsJson: jsonEncode(cloudUpdated.map((e) => e.toJson()).toList()),
      );
      await _storage.saveUserProfile(_userProfile!);
      notifyListeners();
    }

    return completedAssignment;
  }

  /// Öğrencinin tamamladığı veya listeden kaldırmak istediği ödevi siler
  Future<void> removeStudentAssignment(String assignmentId) async {
    if (_userProfile == null) return;
    final current = studentAssignments;
    final updated = current.where((a) => a.id != assignmentId).toList();
    _userProfile = _userProfile!.copyWith(
      assignmentsJson: jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    await _storage.saveUserProfile(_userProfile!);
    notifyListeners();

    _firebaseService.deleteStudentAssignment(
      studentId: _userProfile!.id,
      assignmentId: assignmentId,
    );
  }

  /// Öğrenci öğretmenine mesaj gönderir
  Future<bool> sendMessageToMyTeacher(String text) async {
    if (_userProfile == null || text.trim().isEmpty) return false;
    final msg = CoachMessageModel(
      id: const Uuid().v4(),
      senderId: _userProfile!.id,
      senderName: _userProfile!.fullName,
      senderRole: 'student',
      message: text.trim(),
      createdAt: DateTime.now(),
      isRead: false,
    );

    final optimistic = [...studentMessages, msg];
    _userProfile = _userProfile!.copyWith(
      messagesJson: jsonEncode(optimistic.map((e) => e.toJson()).toList()),
    );
    await _storage.saveUserProfile(_userProfile!);
    notifyListeners();

    final cloudUpdated = await _firebaseService.sendCoachMessage(
      studentId: _userProfile!.id,
      message: msg,
    );
    if (cloudUpdated != null && _userProfile != null) {
      _userProfile = _userProfile!.copyWith(
        messagesJson: jsonEncode(cloudUpdated.map((e) => e.toJson()).toList()),
      );
      await _storage.saveUserProfile(_userProfile!);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Öğretmenden gelen mesajları okundu olarak işaretler
  Future<void> markTeacherMessagesAsRead() async {
    if (_userProfile == null || unreadTeacherMessagesCount == 0) return;
    final updated = studentMessages.map((m) {
      if (m.senderRole == 'teacher' && !m.isRead) {
        return m.copyWith(isRead: true);
      }
      return m;
    }).toList();

    _userProfile = _userProfile!.copyWith(
      messagesJson: jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
    await _storage.saveUserProfile(_userProfile!);
    notifyListeners();

    await _firebaseService.markMessagesAsRead(
      studentId: _userProfile!.id,
      readerRole: 'student',
    );
  }

  Future<bool> sendVerificationEmail() async {
    if (_userProfile == null) return false;
    return await _firebaseService.sendVerificationEmail(email: _userProfile!.email);
  }

  Future<bool> checkEmailVerification() async {
    if (_userProfile == null) return false;

    // 1. Önce Firestore bulutundaki güncel onay durumuna bak (Admin paneli / Konsol onayı)
    try {
      final cloudData = await _firebaseService.fetchCloudUserData(_userProfile!.id);
      if (cloudData != null && cloudData['isEmailVerified'] == true) {
        await setEmailVerified(true);
        return true;
      }
    } catch (_) {}

    // 2. Firebase Auth e-posta doğrulama linkine tıklandı mı kontrol et (açık oturum üzerinden)
    final isVerified = await _firebaseService.checkEmailVerified(email: _userProfile!.email);
    if (isVerified && !_userProfile!.isEmailVerified) {
      await setEmailVerified(true);
    }
    return isVerified;
  }

  List<UserProfileModel> get savedProfiles => _storage.loadAllUserProfiles();

  UserProfileModel? findProfileByEmail(String email) {
    return _storage.findProfileByEmail(email);
  }

  /// E-posta ve şifre ile giriş yap (Firebase Auth oturumu; çevrimdışıysa yerel şifre özeti)
  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.toLowerCase().trim();
    lastLoginMessage = null;
    sessionMessage = null;
    if (password.isEmpty) return false;
    final inputHash = UserProfileModel.hashPassword(cleanEmail, password);

    // 1. Önce Firebase Auth ile şifreyi sunucuda doğrula (başarılıysa oturum açılır)
    var authResult = await _firebaseService.verifyPasswordWithFirebaseAuth(
      email: cleanEmail,
      password: password,
    );
    if (authResult == AuthVerifyResult.wrongPassword) {
      return false;
    }

    UserProfileModel? profile = _storage.findProfileByEmail(cleanEmail);

    if (authResult != AuthVerifyResult.valid) {
      // userNotFound (eski/legacy hesap) veya networkError (çevrimdışı): yerel şifre özetine bak
      final storedHash = profile?.passwordHash;
      if (profile == null || storedHash == null || storedHash.isEmpty) {
        if (authResult == AuthVerifyResult.userNotFound) {
          // GÜVENLİK: Şifresi hiç tanımlanmamış hesapta girilen şifreyi KABUL ETME.
          // E-postanın gerçek sahibine şifre belirleme bağlantısı gönder.
          final err = await _firebaseService.sendPasswordSetupEmail(cleanEmail);
          lastLoginMessage = err == null
              ? 'Bu hesap için henüz şifre belirlenmemiş. $cleanEmail adresine şifre belirleme bağlantısı gönderdik. '
                'E-postadaki bağlantıyla şifreni belirleyip tekrar giriş yapabilirsin. Gmail hesabıysa "Google ile Giriş Yap" da kullanabilirsin.'
              : 'Bu hesap için henüz şifre belirlenmemiş. "Şifremi Unuttum" ile şifre belirleyebilir veya Gmail hesabıysa "Google ile Giriş Yap" kullanabilirsin.';
        }
        return false;
      }
      if (storedHash != inputHash) return false;
      if (authResult == AuthVerifyResult.userNotFound) {
        // Eski hesabı Firebase Auth'a taşı (oturum da açılır)
        final err = await _firebaseService.createAuthAccount(email: cleanEmail, password: password);
        if (err == null) authResult = AuthVerifyResult.valid;
      }
    }

    if (authResult == AuthVerifyResult.valid) {
      // Oturum açık: güncel profili buluttan al
      try {
        final cloudProfile = await _firebaseService.fetchProfileByEmail(cleanEmail);
        if (cloudProfile != null) profile = cloudProfile;
      } catch (e) {
        debugPrint('Cloud profil getirme hatası (yerel kullanılıyor): $e');
      }
      if (profile == null) {
        await _firebaseService.signOutAuth();
        lastLoginMessage = 'Bu e-posta ile bir kullanıcı profili bulunamadı. Lütfen "Kayıt Ol" sekmesinden hesap oluşturun.';
        return false;
      }
    }

    // Yerel (çevrimdışı) giriş için sadece şifre özeti tutulur; şifrenin kendisi saklanmaz
    profile = profile!.copyWith(passwordHash: inputHash);
    _userProfile = profile;
    await _storage.saveUserProfile(profile);
    notifyListeners();
    if (authResult == AuthVerifyResult.valid) {
      _afterSignIn();
    }
    return true;
  }

  /// Şifre sıfırlama bağlantısı gönderir
  Future<String?> sendPasswordResetEmail(String email) {
    return _firebaseService.sendPasswordResetEmail(email);
  }

  /// Apple veya Google ile doğrudan giriş yapma (Eğer kayıtlıysa)
  Future<bool> loginWithSocialEmail(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    // Sosyal giriş servisi Firebase oturumunu açmış olmalı; e-posta oradan gelir
    if (_firebaseService.currentAuthEmail != cleanEmail) return false;
    sessionMessage = null;
    await _storage.setLastSocialEmail(cleanEmail);

    // 1. Önce Firestore bulutundan ara
    try {
      final cloudProfile = await _firebaseService.fetchProfileByEmail(cleanEmail);
      if (cloudProfile != null) {
        _userProfile = cloudProfile;
        await _storage.saveUserProfile(cloudProfile);
        notifyListeners();
        _afterSignIn();
        return true;
      }
    } catch (e) {
      debugPrint('Sosyal giriş bulut sorgulama hatası: $e');
    }

    // 2. Bulutta yoksa yerelde ara
    final existing = _storage.findProfileByEmail(cleanEmail);
    if (existing != null) {
      _userProfile = existing;
      await _storage.saveUserProfile(existing);
      notifyListeners();
      _afterSignIn();
      return true;
    }

    return false;
  }

  /// Sosyal hesapla (Google / Apple) ilk kez giriş yapan kullanıcıyı form doldurtmadan otomatik kaydeder
  Future<UserProfileModel> registerSocialUser({
    required String email,
    String? displayName,
    String role = 'student',
    String? targetExam,
    String? teacherCodeInput,
    String? targetDepartment,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    await _storage.setLastSocialEmail(cleanEmail);

    // Zaten kayıtlıysa yeni kopya oluşturma, mevcut olanı aktifleştir
    final existing = await _firebaseService.fetchProfileByEmail(cleanEmail) ?? _storage.findProfileByEmail(cleanEmail);
    if (existing != null) {
      _userProfile = existing;
      await _storage.saveUserProfile(existing);
      notifyListeners();
      _afterSignIn();
      return existing;
    }

    // Ad ve soyadı varsa displayName'den, yoksa e-posta başlığından temiz şekilde türet
    String firstName = '';
    String lastName = '';
    if (displayName != null && displayName.trim().isNotEmpty) {
      final parts = displayName.trim().split(RegExp(r'\s+'));
      firstName = parts.first;
      if (parts.length > 1) {
        lastName = parts.sublist(1).join(' ');
      }
    }
    if (firstName.isEmpty) {
      final namePart = cleanEmail.split('@').first;
      final clean = namePart.replaceAll(RegExp(r'[\._0-9]'), ' ').trim();
      final words = clean.split(' ').where((w) => w.isNotEmpty).toList();
      if (words.isNotEmpty) {
        firstName = words.first[0].toUpperCase() + words.first.substring(1).toLowerCase();
        if (words.length > 1) {
          lastName = words.sublist(1).map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');
        }
      } else {
        firstName = role == 'teacher' ? 'Öğretmen' : 'Öğrenci';
      }
    }

    final isTeacher = role == 'teacher';
    final exam = isTeacher ? 'Öğretmen / Koç' : (targetExam ?? ExamTypes.availableExams.first);
    final defDept = isTeacher ? null : TargetDepartmentsData.getDefaultDepartmentForExam(exam);
    final deptToSave = isTeacher
        ? (targetDepartment != null && targetDepartment.isNotEmpty ? targetDepartment : 'Öğretmen / Eğitim Koçu')
        : (targetDepartment ?? defDept?.name ?? 'Genel Başarı Hedefi');

    await registerUser(
      firstName: firstName,
      lastName: lastName,
      email: cleanEmail,
      birthDate: isTeacher ? DateTime(1995, 1, 1) : DateTime(2007, 6, 15),
      targetExam: exam,
      dailyTargetHours: isTeacher ? 0 : (defDept != null && defDept.recommendedHours > 0 ? defDept.recommendedHours : 3),
      targetDepartment: deptToSave,
      targetScore: isTeacher ? 0.0 : (defDept?.baseScore ?? 400.0),
      targetNet: isTeacher ? 0.0 : (defDept?.targetNet ?? 75.0),
      role: role,
      teacherCodeInput: teacherCodeInput,
      emailVerified: true, // Google/Apple e-postayı zaten doğruladı
    );
    if (_userProfile == null) {
      throw StateError('Sosyal kayıt tamamlanamadı');
    }
    _afterSignIn();
    return _userProfile!;
  }

  Future<void> updateProfile(UserProfileModel updated) async {
    _userProfile = updated;
    await _storage.saveUserProfile(updated);
    notifyListeners();

    // Firestore güncellemesi
    _firebaseService.syncUserProfile(updated);
  }

  Future<void> setEmailVerified(bool verified) async {
    if (_userProfile == null) return;
    final updated = _userProfile!.copyWith(isEmailVerified: verified);
    await updateProfile(updated);
  }

  /// Süper Yönetici için bir kullanıcının hesabını siler
  Future<bool> deleteUserAccount(String userId, {String? email}) async {
    final success = await _firebaseService.deleteUser(userId, email: email);
    if (success && _userProfile != null && _userProfile!.id == userId) {
      // Kendi hesabını siliyorsa giriş hesabını (Firebase Auth) da sil
      await _firebaseService.deleteCurrentAuthAccount();
      await logout();
    }
    return success;
  }

  Future<void> logout() async {
    await _firebaseService.signOutAuth();
    _userProfile = null;
    await _storage.clearUserProfile();
    notifyListeners();
  }
}
