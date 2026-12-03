import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'assignment_model.dart';
import 'coach_message_model.dart';
import 'mock_exam_model.dart';
import 'question_log_model.dart';
import 'schedule_item_model.dart';
import 'student_study_stats_model.dart';
import 'study_session_model.dart';

class UserProfileModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final DateTime birthDate;
  final String targetExam;
  final int dailyTargetHours; // Günlük hedef saat (örn: 3)
  final String targetDepartment; // Hedeflenen bölüm / program (örn: Tıp Fakültesi, Hukuk, KPSS Atama)
  final double targetScore; // Hedef taban puan (örn: 505.0)
  final double targetNet; // Hedeflenen toplam net (örn: 105.0)
  final DateTime createdAt;
  final bool isPremium; // Ücretli / Premium üyelik durumu
  final String membershipPlan; // Üyelik planı ('2 Ay Hediye Deneme', 'Öğrenci PRO', 'Öğretmen PRO', 'Ücretsiz')
  final bool isEmailVerified; // E-posta adresi doğrulandı mı?
  final String? coachNote; // Koçun öğrenciye özel haftalık değerlendirmesi / tavsiyesi
  final DateTime? coachNoteUpdatedAt;

  // Yeni Rol, 2 Ay Hediye Deneme & Öğretmen-Öğrenci Sistemi Alanları
  final String role; // 'student' veya 'teacher'
  final String? teacherCode; // Öğretmenlerin paylaşacağı koç kodu (örn: KOC-4829)
  final String? teacherId; // Öğrencinin bağlı olduğu öğretmenin ID'si
  final String? teacherName; // Öğrencinin bağlı olduğu öğretmenin adı
  final String? teacherEmail; // Öğrencinin bağlı olduğu öğretmenin e-postası
  final DateTime? trialEndsAt; // İlk 2 ay (60 gün) hediye deneme bitiş tarihi
  final DateTime? premiumExpiresAt; // Tanımlanan 60 Günlük PRO üyelik bitiş tarihi
  final String? studyStatsJson; // Öğrencinin çalışma özeti JSON verisi
  final String? assignmentsJson; // Öğretmenin verdiği ödevler JSON listesi
  final String? messagesJson; // Öğretmen-Öğrenci mesajları JSON listesi
  final String? mockExamsJson; // Öğrencinin deneme sınavları JSON listesi
  final String? questionLogsJson; // Öğrencinin soru çözümleri JSON listesi
  final String? studySessionsJson; // Öğrencinin kronometre/pomodoro oturumları JSON listesi
  final String? scheduleItemsJson; // Öğrencinin haftalık çalışma programı JSON listesi

  // Kurum / Organizasyon Sistemi Alanları
  final String? institutionId; // Bağlı olduğu kurum ID
  final String? institutionName; // Kurum Adı (örn: Kuzey Akademi)
  final String? institutionRole; // 'owner' (kurucu), 'coach' (üye koç), 'student' (öğrenci)
  final String? institutionStatus; // 'pending' (onay bekliyor), 'approved' (aktif)
  final String? institutionLogoBase64; // Kurum Logosu

  // Öğrenci Okul & Sınıf Bilgileri
  final String? schoolName; // Öğrencinin okuduğu okul / kurum adı
  final String? gradeLevel; // Sınıf düzeyi (örn: 12. Sınıf, Mezun, 8. Sınıf)
  final String? passwordHash; // Tuzlanmış SHA-256 şifre özeti (çevrimdışı ve legacy doğrulama için)

  const UserProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.birthDate,
    required this.targetExam,
    this.dailyTargetHours = 3,
    this.targetDepartment = 'Genel Başarı Hedefi',
    this.targetScore = 400.0,
    this.targetNet = 75.0,
    required this.createdAt,
    this.isPremium = false,
    this.membershipPlan = '2 Ay Hediye Deneme',
    this.isEmailVerified = false,
    this.coachNote,
    this.coachNoteUpdatedAt,
    this.role = 'student',
    this.teacherCode,
    this.teacherId,
    this.teacherName,
    this.teacherEmail,
    this.trialEndsAt,
    this.premiumExpiresAt,
    this.studyStatsJson,
    this.assignmentsJson,
    this.messagesJson,
    this.mockExamsJson,
    this.questionLogsJson,
    this.studySessionsJson,
    this.scheduleItemsJson,
    this.institutionId,
    this.institutionName,
    this.institutionRole,
    this.institutionStatus,
    this.institutionLogoBase64,
    this.schoolName,
    this.gradeLevel,
    this.passwordHash,
  });

  String get fullName => '$firstName $lastName'.trim();

  bool get isTeacher => role == 'teacher';
  bool get isStudent => role != 'teacher';

  /// Kurum aidiyeti ve yetkileri
  bool get hasInstitution => institutionId != null && institutionId!.isNotEmpty;
  bool get isInstitutionApproved => institutionStatus == 'approved';
  bool get isInstitutionPending => institutionStatus == 'pending';
  bool get isInstitutionOwner => isTeacher && institutionRole == 'owner';

  /// Öğretmen branşı veya uzmanlık alanı
  String get teacherSpecialty =>
      (isTeacher && targetDepartment.isNotEmpty && targetDepartment != 'Genel Başarı Hedefi')
          ? targetDepartment
          : 'Öğretmen / Eğitim Koçu';

  /// İlk 2 ay (60 gün) hediye deneme bitiş tarihi
  DateTime get effectiveTrialEndDate =>
      trialEndsAt ?? createdAt.add(const Duration(days: 60));

  /// Kullanıcı şu an 2 aylık hediye deneme süresinde mi?
  bool get isInFreeTrial => DateTime.now().isBefore(effectiveTrialEndDate);

  /// Ücretsiz deneme süresinden kalan gün sayısı
  int get remainingTrialDays {
    final diffHours = effectiveTrialEndDate.difference(DateTime.now()).inHours;
    if (diffHours <= 0) return 0;
    return (diffHours / 24).ceil();
  }

  /// Premium süresi şu anda aktif mi?
  /// Eğer isPremium true ise ve premiumExpiresAt henüz geçmemişse aktiftir.
  bool get isPremiumActive {
    if (!isPremium) return false;
    if (premiumExpiresAt == null) return true; // Eski kayıtlar için geriye dönük uyumluluk
    return DateTime.now().isBefore(premiumExpiresAt!);
  }

  /// Kalan Premium gün sayısı (Süre takibi)
  int get remainingPremiumDays {
    if (!isPremium) return 0;
    if (premiumExpiresAt == null) return 60;
    final diffHours = premiumExpiresAt!.difference(DateTime.now()).inHours;
    if (diffHours <= 0) return 0;
    return (diffHours / 24).ceil();
  }

  /// Kullanıcının Premium süresi daha önce tanımlanmış ama artık süresi dolmuş mu?
  bool get isPremiumExpired =>
      isPremium && premiumExpiresAt != null && DateTime.now().isAfter(premiumExpiresAt!);

  /// PRO özelliklere erişim var mı? (Aktif Premium süresi VEYA 60 Günlük ilk deneme süresi)
  bool get hasProAccess => isPremiumActive || isInFreeTrial;

  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  StudentStudyStatsModel get studyStats {
    if (studyStatsJson == null || studyStatsJson!.isEmpty) {
      return const StudentStudyStatsModel();
    }
    try {
      final decoded = jsonDecode(studyStatsJson!);
      if (decoded is Map<String, dynamic>) {
        return StudentStudyStatsModel.fromJson(decoded);
      }
    } catch (_) {}
    return const StudentStudyStatsModel();
  }

  List<AssignmentModel> get assignments {
    if (assignmentsJson == null || assignmentsJson!.isEmpty) return [];
    try {
      final decoded = jsonDecode(assignmentsJson!);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => AssignmentModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  int get pendingAssignmentsCount =>
      assignments.where((a) => !a.isCompleted).length;

  List<CoachMessageModel> get messages {
    if (messagesJson == null || messagesJson!.isEmpty) return [];
    try {
      final decoded = jsonDecode(messagesJson!);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => CoachMessageModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  List<MockExamModel> get mockExams {
    if (mockExamsJson == null || mockExamsJson!.isEmpty) return [];
    try {
      final decoded = jsonDecode(mockExamsJson!);
      if (decoded is List) {
        final list = decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => MockExamModel.fromJson(e))
            .toList();
        list.sort((a, b) => b.date.compareTo(a.date));
        return list;
      }
    } catch (_) {}
    return [];
  }

  List<QuestionLogModel> get questionLogs {
    if (questionLogsJson == null || questionLogsJson!.isEmpty) return [];
    try {
      final decoded = jsonDecode(questionLogsJson!);
      if (decoded is List) {
        final list = decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => QuestionLogModel.fromJson(e))
            .toList();
        list.sort((a, b) => b.date.compareTo(a.date));
        return list;
      }
    } catch (_) {}
    return [];
  }

  List<StudySessionModel> get studySessions {
    if (studySessionsJson == null || studySessionsJson!.isEmpty) return [];
    try {
      final decoded = jsonDecode(studySessionsJson!);
      if (decoded is List) {
        final list = decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => StudySessionModel.fromJson(e))
            .toList();
        list.sort((a, b) => b.date.compareTo(a.date));
        return list;
      }
    } catch (_) {}
    return [];
  }

  List<ScheduleItemModel> get scheduleItems {
    if (scheduleItemsJson == null || scheduleItemsJson!.isEmpty) return [];
    try {
      final decoded = jsonDecode(scheduleItemsJson!);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => ScheduleItemModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'birthDate': birthDate.toIso8601String(),
      'targetExam': targetExam,
      'dailyTargetHours': dailyTargetHours,
      'targetDepartment': targetDepartment,
      'targetScore': targetScore,
      'targetNet': targetNet,
      'createdAt': createdAt.toIso8601String(),
      'isPremium': isPremium,
      'membershipPlan': membershipPlan,
      'isEmailVerified': isEmailVerified,
      'coachNote': coachNote,
      'coachNoteUpdatedAt': coachNoteUpdatedAt?.toIso8601String(),
      'role': role,
      'teacherCode': teacherCode,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'teacherEmail': teacherEmail,
      'trialEndsAt': effectiveTrialEndDate.toIso8601String(),
      'premiumExpiresAt': premiumExpiresAt?.toIso8601String(),
      'studyStatsJson': studyStatsJson,
      'assignmentsJson': assignmentsJson,
      'messagesJson': messagesJson,
      'mockExamsJson': mockExamsJson,
      'questionLogsJson': questionLogsJson,
      'studySessionsJson': studySessionsJson,
      'scheduleItemsJson': scheduleItemsJson,
      'institutionId': institutionId,
      'institutionName': institutionName,
      'institutionRole': institutionRole,
      'institutionStatus': institutionStatus,
      'institutionLogoBase64': institutionLogoBase64,
      'schoolName': schoolName,
      'gradeLevel': gradeLevel,
      'passwordHash': passwordHash,
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final created = json['createdAt'] != null
        ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
        : DateTime.now();

    return UserProfileModel(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      birthDate: json['birthDate'] != null
          ? (DateTime.tryParse(json['birthDate'] as String) ?? DateTime(2006, 1, 1))
          : DateTime(2006, 1, 1),
      targetExam: json['targetExam'] as String? ?? 'YKS (Sayısal)',
      dailyTargetHours: (json['dailyTargetHours'] as num?)?.toInt() ?? 3,
      targetDepartment: json['targetDepartment'] as String? ?? 'Genel Başarı Hedefi',
      targetScore: (json['targetScore'] as num?)?.toDouble() ?? 400.0,
      targetNet: (json['targetNet'] as num?)?.toDouble() ?? 75.0,
      createdAt: created,
      isPremium: json['isPremium'] as bool? ?? false,
      membershipPlan: json['membershipPlan'] as String? ?? '2 Ay Hediye Deneme',
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      coachNote: json['coachNote'] as String?,
      coachNoteUpdatedAt: json['coachNoteUpdatedAt'] != null
          ? DateTime.tryParse(json['coachNoteUpdatedAt'] as String)
          : null,
      role: json['role'] as String? ?? 'student',
      teacherCode: json['teacherCode'] as String?,
      teacherId: json['teacherId'] as String?,
      teacherName: json['teacherName'] as String?,
      teacherEmail: json['teacherEmail'] as String?,
      trialEndsAt: json['trialEndsAt'] != null
          ? DateTime.tryParse(json['trialEndsAt'] as String)
          : created.add(const Duration(days: 60)),
      premiumExpiresAt: json['premiumExpiresAt'] != null
          ? DateTime.tryParse(json['premiumExpiresAt'] as String)
          : null,
      studyStatsJson: json['studyStatsJson'] as String?,
      assignmentsJson: json['assignmentsJson'] as String?,
      messagesJson: json['messagesJson'] as String?,
      mockExamsJson: json['mockExamsJson'] as String?,
      questionLogsJson: json['questionLogsJson'] as String?,
      studySessionsJson: json['studySessionsJson'] as String?,
      scheduleItemsJson: json['scheduleItemsJson'] as String?,
      institutionId: json['institutionId'] as String?,
      institutionName: json['institutionName'] as String?,
      institutionRole: json['institutionRole'] as String?,
      institutionStatus: json['institutionStatus'] as String?,
      institutionLogoBase64: json['institutionLogoBase64'] as String?,
      schoolName: json['schoolName'] as String?,
      gradeLevel: json['gradeLevel'] as String?,
      passwordHash: json['passwordHash'] as String?,
    );
  }

  UserProfileModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    DateTime? birthDate,
    String? targetExam,
    int? dailyTargetHours,
    String? targetDepartment,
    double? targetScore,
    double? targetNet,
    DateTime? createdAt,
    bool? isPremium,
    String? membershipPlan,
    bool? isEmailVerified,
    String? coachNote,
    DateTime? coachNoteUpdatedAt,
    String? role,
    String? teacherCode,
    String? teacherId,
    String? teacherName,
    String? teacherEmail,
    bool clearTeacher = false,
    DateTime? trialEndsAt,
    DateTime? premiumExpiresAt,
    bool clearPremiumExpiresAt = false,
    String? studyStatsJson,
    String? assignmentsJson,
    String? messagesJson,
    String? mockExamsJson,
    String? questionLogsJson,
    String? studySessionsJson,
    String? scheduleItemsJson,
    String? institutionId,
    String? institutionName,
    String? institutionRole,
    String? institutionStatus,
    String? institutionLogoBase64,
    bool clearInstitution = false,
    String? schoolName,
    String? gradeLevel,
    String? passwordHash,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      targetExam: targetExam ?? this.targetExam,
      dailyTargetHours: dailyTargetHours ?? this.dailyTargetHours,
      targetDepartment: targetDepartment ?? this.targetDepartment,
      targetScore: targetScore ?? this.targetScore,
      targetNet: targetNet ?? this.targetNet,
      createdAt: createdAt ?? this.createdAt,
      isPremium: isPremium ?? this.isPremium,
      membershipPlan: membershipPlan ?? this.membershipPlan,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      coachNote: coachNote ?? this.coachNote,
      coachNoteUpdatedAt: coachNoteUpdatedAt ?? this.coachNoteUpdatedAt,
      role: role ?? this.role,
      teacherCode: teacherCode ?? this.teacherCode,
      teacherId: clearTeacher ? null : (teacherId ?? this.teacherId),
      teacherName: clearTeacher ? null : (teacherName ?? this.teacherName),
      teacherEmail: clearTeacher ? null : (teacherEmail ?? this.teacherEmail),
      trialEndsAt: trialEndsAt ?? this.trialEndsAt,
      premiumExpiresAt: clearPremiumExpiresAt
          ? null
          : (premiumExpiresAt ?? this.premiumExpiresAt),
      studyStatsJson: studyStatsJson ?? this.studyStatsJson,
      assignmentsJson: assignmentsJson ?? this.assignmentsJson,
      messagesJson: messagesJson ?? this.messagesJson,
      mockExamsJson: mockExamsJson ?? this.mockExamsJson,
      questionLogsJson: questionLogsJson ?? this.questionLogsJson,
      studySessionsJson: studySessionsJson ?? this.studySessionsJson,
      scheduleItemsJson: scheduleItemsJson ?? this.scheduleItemsJson,
      institutionId: clearInstitution ? null : (institutionId ?? this.institutionId),
      institutionName: clearInstitution ? null : (institutionName ?? this.institutionName),
      institutionRole: clearInstitution ? null : (institutionRole ?? this.institutionRole),
      institutionStatus: clearInstitution ? null : (institutionStatus ?? this.institutionStatus),
      institutionLogoBase64: clearInstitution ? null : (institutionLogoBase64 ?? this.institutionLogoBase64),
      schoolName: schoolName ?? this.schoolName,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  /// E-posta ve şifreden tuzlanmış SHA-256 özeti üretir
  static String hashPassword(String email, String password) {
    final normalized = '${email.trim().toLowerCase()}:$password';
    return sha256.convert(utf8.encode(normalized)).toString();
  }
}

class GradeLevels {
  static const List<String> availableGrades = [
    '7. Sınıf',
    '8. Sınıf',
    '9. Sınıf',
    '10. Sınıf',
    '11. Sınıf',
    '12. Sınıf',
    'Mezun',
    'Üniversite / KPSS',
  ];

  static String defaultForExam(String exam) {
    final lower = exam.toLowerCase();
    if (lower.contains('lgs')) return '8. Sınıf';
    if (lower.contains('kpss') || lower.contains('ags') || lower.contains('hmgs') || lower.contains('dgs') || lower.contains('ales')) {
      return 'Üniversite / KPSS';
    }
    return '12. Sınıf';
  }

  /// Sadece aktif ortaokul/lise sınıfları (8-12. sınıf) için okul adı zorunludur;
  /// Mezun ve Üniversite / KPSS adaylarından okul adı zorunlu tutulmaz.
  static bool requiresSchool(String? grade) {
    if (grade == null || grade.trim().isEmpty) return true;
    return grade != 'Mezun' && grade != 'Üniversite / KPSS';
  }
}

class ExamTypes {
  static const List<String> availableExams = [
    'YKS (Sayısal)',
    'YKS (Eşit Ağırlık)',
    'YKS (Sözel)',
    'YKS (Dil)',
    'YKS (Sadece TYT)',
    'LGS (Lise Giriş)',
    'AGS (Milli Eğitim Akademisi Giriş Sınavı)',
    'HMGS (Hukuk Mesleklerine Giriş Sınavı)',
    'İYÖS (İdari Yargı Ön Sınavı)',
    'KPSS (Genel Yetenek - Kültür)',
    'KPSS (Eğitim Bilimleri)',
    'KPSS (Alan Bilgisi)',
    'KPSS (Ön Lisans)',
    'KPSS (Ortaöğretim)',
    'DGS (Dikey Geçiş)',
    'ALES',
    'MSÜ (Milli Savunma Üniversitesi)',
    'YDS / YÖKDİL',
    'TUS',
    'DUS (Diş Hekimliğinde Uzmanlık)',
    'EKPSS',
    'Genel Sınav Hazırlığı',
  ];
}
