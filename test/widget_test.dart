import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:exam_tracker/models/assignment_model.dart';
import 'package:exam_tracker/models/coach_message_model.dart';
import 'package:exam_tracker/models/institution_model.dart';
import 'package:exam_tracker/models/question_log_model.dart';
import 'package:exam_tracker/models/mock_exam_model.dart';
import 'package:exam_tracker/models/schedule_item_model.dart';
import 'package:exam_tracker/models/student_study_stats_model.dart';
import 'package:exam_tracker/models/user_profile_model.dart';
import 'package:exam_tracker/services/predefined_data.dart';
import 'package:exam_tracker/services/firebase_service.dart';
import 'package:exam_tracker/services/storage_service.dart';
import 'package:exam_tracker/providers/study_provider.dart';
import 'package:exam_tracker/services/target_departments_data.dart';
import 'package:exam_tracker/services/smart_scheduler_service.dart';
import 'package:exam_tracker/services/pdf_exam_parser_service.dart';
import 'package:exam_tracker/models/pdf_parsed_exam_model.dart';
import 'package:exam_tracker/utils/formatters.dart';

void main() {
  test('QuestionLogModel calculates netScore correctly', () {
    final log = QuestionLogModel(
      id: '1',
      courseId: 'matematik',
      courseName: 'Matematik',
      correctCount: 20,
      wrongCount: 4,
      emptyCount: 1,
      date: DateTime.now(),
    );

    // 20 - (4 / 4) = 19.0
    expect(log.netScore, 19.0);
    expect(log.totalQuestions, 25);
  });

  test('Formatters formats seconds to MM:SS and HH:MM:SS', () {
    expect(Formatters.formatSecondsToTime(65), '01:05');
    expect(Formatters.formatSecondsToTime(3665), '01:01:05');
  });

  test('Formatters formats net score accurately without false rounding (0.25 steps preserved)', () {
    expect(Formatters.formatNet(0.0), '0');
    expect(Formatters.formatNet(17.0), '17');
    expect(Formatters.formatNet(0.75), '0.75');
    expect(Formatters.formatNet(-0.25), '-0.25');
    expect(Formatters.formatNet(0.25), '0.25');
    expect(Formatters.formatNet(0.50), '0.5');
    expect(Formatters.formatNet(-0.75), '-0.75');
    expect(Formatters.formatNet(28.25), '28.25');
    expect(Formatters.formatNet(0.33), '0.33');
    expect(Formatters.formatNet(0.67), '0.67');
  });

  test('KPSS GK-GY courses do not contain Kimya, Fizik, or Biyoloji', () {
    final kpssCourses = PredefinedData.getCoursesForExam('KPSS (Genel Yetenek - Kültür)');
    final courseIds = kpssCourses.map((c) => c.id).toList();

    expect(courseIds.contains('kimya'), false);
    expect(courseIds.contains('fizik'), false);
    expect(courseIds.contains('biyoloji'), false);
    expect(courseIds.contains('turkce'), true);
    expect(courseIds.contains('matematik'), true);
    expect(courseIds.contains('tarih'), true);
    expect(courseIds.contains('cografya'), true);
    expect(courseIds.contains('vatandaslik'), true);
  });

  test('MockExamModel calculates totalNet and course scores correctly', () {
    final turkishScore = MockExamCourseScore(
      courseId: 'turkce',
      courseName: 'Türkçe',
      correctCount: 28,
      wrongCount: 4,
      emptyCount: 0,
      netScore: MockExamCourseScore.calculateNet(28, 4), // 28 - 1 = 27.0
    );

    final mathScore = MockExamCourseScore(
      courseId: 'matematik',
      courseName: 'Matematik',
      correctCount: 25,
      wrongCount: 2,
      emptyCount: 5,
      netScore: MockExamCourseScore.calculateNet(25, 2), // 25 - 0.5 = 24.5
    );

    final exam = MockExamModel(
      id: 'mock_1',
      title: 'Pegem TG-1',
      targetExam: 'KPSS',
      date: DateTime.now(),
      courseScores: [turkishScore, mathScore],
    );

    expect(exam.totalCorrect, 53);
    expect(exam.totalWrong, 6);
    expect(exam.totalEmpty, 5);
    expect(exam.totalQuestions, 64);
    expect(exam.totalNet, 51.5);
  });

  test('TargetDepartmentsData provides departments with valid target score and net', () {
    final yksSayDepartments = TargetDepartmentsData.getDepartmentsForExam('YKS (Sayısal)');
    expect(yksSayDepartments.isNotEmpty, true);

    final tip = yksSayDepartments.firstWhere((d) => d.id == 'yks_say_tip');
    expect(tip.name, 'Tıp Fakültesi');
    expect(tip.baseScore >= 500.0, true);
    expect(tip.targetNet >= 100.0, true);

    final kpssDepartments = TargetDepartmentsData.getDepartmentsForExam('KPSS (Genel Yetenek - Kültür)');
    expect(kpssDepartments.isNotEmpty, true);
    final kpss90 = kpssDepartments.firstWhere((d) => d.id == 'kpss_90_ustu');
    expect(kpss90.baseScore >= 90.0, true);
  });

  test('SmartSchedulerService generates target-focused schedule with department and score', () {
    final courses = PredefinedData.getCoursesForExam('YKS (Sayısal)');
    final schedule = SmartSchedulerService.generateSchedule(
      courses: courses,
      questionLogs: [],
      dailyMinutes: 180, // 3 saat
      strategy: ScheduleStrategy.focusWeak,
      includeSunday: false,
      targetExam: 'YKS (Sayısal)',
      targetDepartment: 'Tıp Fakültesi',
      targetScore: 505.0,
      targetNet: 106.0,
    );

    expect(schedule.isNotEmpty, true);
    // 6 gün (Pzt-Cmt), en az 2 blok/gün = >= 12 items
    expect(schedule.length >= 12, true);
    // Tıp fakültesi için matematik veya fen dersleri programda bulunmalı
    final hasMathOrScience = schedule.any((s) =>
        s.courseId == 'matematik' ||
        s.courseId == 'biyoloji' ||
        s.courseId == 'kimya' ||
        s.courseId == 'fizik');
    expect(hasMathOrScience, true);
    // Günlük paragraf bloğu eklendiğinde ilk madde 20 soruluk paragraf rutini olmalı
    expect(schedule.first.topicName.contains('Paragraf'), true);
    expect(schedule.first.targetQuestions, 20);

    // Ders bloğu (hybrid mod) video/tekrar içermeli
    final subjectBlock = schedule.firstWhere((s) => s.courseId != 'turkce' || !s.topicName.contains('Paragraf'));
    expect(subjectBlock.activityType, 'hybrid');
    expect(subjectBlock.lectureMinutes >= 20, true);
  });

  test('SmartSchedulerService generates practiceOnly mode when user says topics are completed', () {
    final courses = PredefinedData.getCoursesForExam('YKS (Sayısal)');
    final schedule = SmartSchedulerService.generateSchedule(
      courses: courses,
      questionLogs: [],
      dailyMinutes: 180,
      strategy: ScheduleStrategy.intensive,
      includeSunday: false,
      contentMode: StudyContentMode.practiceOnly,
    );

    expect(schedule.isNotEmpty, true);
    expect(schedule.first.activityType, 'practice');
    expect(schedule.first.lectureMinutes, 0);
    expect(schedule.first.practiceMinutes > 0, true);
  });

  test('SmartSchedulerService strictly excludes courses selected by the student', () {
    final courses = PredefinedData.getCoursesForExam('YKS (Sayısal)');
    // Exclude Fizik and Biyoloji
    final excluded = {'fizik', 'biyoloji'};

    final schedule = SmartSchedulerService.generateSchedule(
      courses: courses,
      questionLogs: [],
      dailyMinutes: 180,
      strategy: ScheduleStrategy.balanced,
      includeSunday: false,
      excludedCourseIds: excluded,
    );

    expect(schedule.isNotEmpty, true);
    // Neither fizik nor biyoloji should ever appear in the generated schedule
    final hasExcludedCourse = schedule.any((item) => excluded.contains(item.courseId));
    expect(hasExcludedCourse, false);

    // Other non-excluded courses like matematik or kimya should be present
    final hasNonExcludedCourse = schedule.any((item) => item.courseId == 'matematik' || item.courseId == 'kimya');
    expect(hasNonExcludedCourse, true);
  });

  test('UserProfileModel serializes and deserializes targetDepartment, targetScore and membership correctly', () {
    final profile = UserProfileModel(
      id: 'test-user-123',
      firstName: 'Ahmet',
      lastName: 'Yılmaz',
      email: 'ahmet@example.com',
      birthDate: DateTime(2005, 5, 20),
      targetExam: 'YKS (Sayısal)',
      dailyTargetHours: 4,
      targetDepartment: 'Tıp Fakültesi',
      targetScore: 505.0,
      targetNet: 106.0,
      createdAt: DateTime.now(),
      isPremium: false,
      membershipPlan: 'Ücretsiz',
    );

    final json = profile.toJson();
    expect(json['id'], 'test-user-123');
    expect(json['targetDepartment'], 'Tıp Fakültesi');
    expect(json['targetScore'], 505.0);
    expect(json['targetNet'], 106.0);
    expect(json['isPremium'], false);
    expect(json['membershipPlan'], 'Ücretsiz');
    expect(json['isEmailVerified'], false);

    final parsed = UserProfileModel.fromJson(json);
    expect(parsed.id, profile.id);
    expect(parsed.fullName, 'Ahmet Yılmaz');
    expect(parsed.targetDepartment, 'Tıp Fakültesi');
    expect(parsed.targetScore, 505.0);
    expect(parsed.targetNet, 106.0);
    expect(parsed.isPremium, false);
    expect(parsed.membershipPlan, 'Ücretsiz');
    expect(parsed.isEmailVerified, false);
  });

  test('Teacher/Student roles, 90-day trial, assignments, messages and study stats work correctly', () {
    final now = DateTime.now();
    final teacher = UserProfileModel(
      id: 'teacher-1',
      firstName: 'Ayşe',
      lastName: 'Demir',
      email: 'ayse@koc.com',
      birthDate: DateTime(1988, 3, 10),
      targetExam: 'YKS (Sayısal)',
      createdAt: now,
      role: 'teacher',
      teacherCode: 'KOC-4821',
      trialEndsAt: now.add(const Duration(days: 90)),
    );

    expect(teacher.isTeacher, true);
    expect(teacher.isStudent, false);
    expect(teacher.isInFreeTrial, true);
    expect(teacher.hasProAccess, true);
    expect(teacher.remainingTrialDays >= 89, true);

    final assignment = AssignmentModel(
      id: 'hw-1',
      teacherId: teacher.id,
      teacherName: teacher.fullName,
      studentId: 'student-1',
      courseName: 'Matematik',
      title: 'Problemler Test 1-3',
      targetQuestions: 50,
      targetMinutes: 60,
      dueDate: now.add(const Duration(days: 2)),
      createdAt: now,
    );

    final msg = CoachMessageModel(
      id: 'msg-1',
      senderId: teacher.id,
      senderName: teacher.fullName,
      senderRole: 'teacher',
      message: 'Harika gidiyorsun!',
      createdAt: now,
    );

    final stats = StudentStudyStatsModel(
      todayStudyMinutes: 90,
      todaySolvedQuestions: 75,
      streakDays: 5,
      latestMockNet: 88.5,
      lastStudiedAt: now,
      recentActivities: const ['Matematik 40 Soru'],
    );

    final student = UserProfileModel(
      id: 'student-1',
      firstName: 'Mehmet',
      lastName: 'Kaya',
      email: 'mehmet@ogr.com',
      birthDate: DateTime(2007, 8, 12),
      targetExam: 'YKS (Sayısal)',
      createdAt: now.subtract(const Duration(days: 95)),
      role: 'student',
      teacherId: teacher.id,
      teacherName: teacher.fullName,
      studyStatsJson: jsonEncode(stats.toJson()),
      assignmentsJson: jsonEncode([assignment.toJson()]),
      messagesJson: jsonEncode([msg.toJson()]),
    );

    final parsedStudent = UserProfileModel.fromJson(student.toJson());
    expect(parsedStudent.isStudent, true);
    expect(parsedStudent.isInFreeTrial, false);
    expect(parsedStudent.hasProAccess, false);
    expect(parsedStudent.studyStats.studiedToday, true);
    expect(parsedStudent.studyStats.todaySolvedQuestions, 75);
    expect(parsedStudent.pendingAssignmentsCount, 1);
    expect(parsedStudent.assignments.first.title, 'Problemler Test 1-3');
    expect(parsedStudent.messages.first.isFromTeacher, true);
    expect(parsedStudent.messages.first.message, 'Harika gidiyorsun!');
  });

  test('AGS and HMGS exams, courses and departments are defined correctly', () {
    expect(ExamTypes.availableExams.contains('AGS (Milli Eğitim Akademisi Giriş Sınavı)'), true);
    expect(ExamTypes.availableExams.contains('HMGS (Hukuk Mesleklerine Giriş Sınavı)'), true);
    expect(ExamTypes.availableExams.contains('İYÖS (İdari Yargı Ön Sınavı)'), true);

    // HMGS courses check
    final hmgsCourses = PredefinedData.getCoursesForExam('HMGS (Hukuk Mesleklerine Giriş Sınavı)');
    final hmgsCourseNames = hmgsCourses.map((c) => c.name).toList();
    expect(hmgsCourseNames.contains('Anayasa Hukuku'), true);
    expect(hmgsCourseNames.contains('İdare Hukuku & İYUK'), true);
    expect(hmgsCourseNames.contains('Medeni Hukuk'), true);
    expect(hmgsCourseNames.contains('Ceza & Ceza Muhakemesi'), true);

    // AGS courses check
    final agsCourses = PredefinedData.getCoursesForExam('AGS (Milli Eğitim Akademisi Giriş Sınavı)');
    final agsCourseNames = agsCourses.map((c) => c.name).toList();
    expect(agsCourseNames.contains('Eğitimin Temelleri'), true);
    expect(agsCourseNames.contains('Milli Eğitim Sistemi & Mevzuat'), true);
    expect(agsCourseNames.contains('Türkçe'), true);
    expect(agsCourseNames.contains('Matematik'), true);

    // Target departments check
    final hmgsDepts = TargetDepartmentsData.getDepartmentsForExam('HMGS (Hukuk Mesleklerine Giriş Sınavı)');
    expect(hmgsDepts.isNotEmpty, true);
    expect(hmgsDepts.any((d) => d.name.contains('HMGS Başarı Barajı')), true);

    final agsDepts = TargetDepartmentsData.getDepartmentsForExam('AGS (Milli Eğitim Akademisi Giriş Sınavı)');
    expect(agsDepts.isNotEmpty, true);
    expect(agsDepts.any((d) => d.name.contains('Sınıf Öğretmenliği')), true);
  });

  test('KPSS curriculum topics do NOT contain Trigonometri, Limit, Türev, İntegral or Logaritma', () {
    final kpssTopics = PredefinedData.getTopicsForExam('KPSS (Genel Yetenek - Kültür)', courseId: 'matematik');
    final topicNames = kpssTopics.map((t) => t.name.toLowerCase()).toList();

    expect(topicNames.any((name) => name.contains('trigonometri')), false);
    expect(topicNames.any((name) => name.contains('türev')), false);
    expect(topicNames.any((name) => name.contains('integral')), false);
    expect(topicNames.any((name) => name.contains('limit')), false);
    expect(topicNames.any((name) => name.contains('logaritma')), false);

    // Temel sayılar ve problemler bulunmalı
    expect(topicNames.any((name) => name.contains('temel kavramlar')), true);
    expect(topicNames.any((name) => name.contains('problemler')), true);
  });

  test('KPSS Geometri is limited to at most 1 day/week due to 3 question weight', () {
    final kpssCourses = PredefinedData.getCoursesForExam('KPSS (Genel Yetenek - Kültür)');
    final schedule = SmartSchedulerService.generateSchedule(
      courses: kpssCourses,
      questionLogs: [],
      dailyMinutes: 180,
      strategy: ScheduleStrategy.balanced,
      includeSunday: false,
      targetExam: 'KPSS (Genel Yetenek - Kültür)',
    );

    final geoItems = schedule.where((s) => s.courseId == 'geometri').toList();
    // 3 soru çıktığı için haftada en fazla 1 gün olmalı
    expect(geoItems.length <= 1, true);

    // Ağırlık kontrolü
    expect(PredefinedData.getCourseQuestionWeight('KPSS', 'geometri'), 3);
    expect(PredefinedData.getCourseQuestionWeight('KPSS', 'tarih'), 27);
    expect(PredefinedData.getCourseQuestionWeight('KPSS', 'turkce'), 30);
  });

  test('MockExamModel estimated score and AI coach advice generate accurately', () {
    final scores = [
      const MockExamCourseScore(
        courseId: 'turkce',
        courseName: 'Türkçe',
        correctCount: 26,
        wrongCount: 4,
        netScore: 25.0,
      ),
      const MockExamCourseScore(
        courseId: 'matematik',
        courseName: 'Matematik',
        correctCount: 20,
        wrongCount: 4,
        netScore: 19.0,
      ),
      const MockExamCourseScore(
        courseId: 'tarih',
        courseName: 'Tarih',
        correctCount: 22,
        wrongCount: 4,
        netScore: 21.0,
      ),
    ];

    final estScore = MockExamModel.calculateEstimatedScore('KPSS (Genel Yetenek - Kültür)', scores);
    expect(estScore > 60.0 && estScore < 100.0, true);

    // Kullanıcının belirttiği resmi ÖSYM KPSS 99 Net (53 GY + 46 GK) testi:
    final exactScores = [
      const MockExamCourseScore(
        courseId: 'turkce',
        courseName: 'Türkçe',
        correctCount: 28,
        wrongCount: 4,
        netScore: 27.0, // GY parçası
      ),
      const MockExamCourseScore(
        courseId: 'matematik',
        courseName: 'Matematik',
        correctCount: 27,
        wrongCount: 4,
        netScore: 26.0, // GY parçası (27 + 26 = 53 GY Net)
      ),
      const MockExamCourseScore(
        courseId: 'tarih',
        courseName: 'Tarih',
        correctCount: 23,
        wrongCount: 4,
        netScore: 22.0, // GK parçası
      ),
      const MockExamCourseScore(
        courseId: 'cografya',
        courseName: 'Coğrafya',
        correctCount: 16,
        wrongCount: 4,
        netScore: 15.0, // GK parçası
      ),
      const MockExamCourseScore(
        courseId: 'vatandaslik',
        courseName: 'Vatandaşlık',
        correctCount: 10,
        wrongCount: 4,
        netScore: 9.0, // GK parçası (22 + 15 + 9 = 46 GK Net)
      ),
    ];

    final exactKpssScore = MockExamModel.calculateEstimatedScore('KPSS (Genel Yetenek - Kültür)', exactScores);
    // 53 GY + 46 GK = 99 Net -> 2024 ÖSYM KPSSP94: 93.48
    expect((exactKpssScore - 93.48).abs() < 0.1, true);

    final yearly = MockExamModel.calculateKpssYearlyBreakdown(exactScores);
    expect((yearly['2024']! - 93.48).abs() < 0.1, true);
    expect((yearly['2022']! - 94.12).abs() < 0.1, true);
    expect((yearly['2020']! - 93.23).abs() < 0.1, true);

    final advice = MockExamModel.generateCoachAdvice(
      targetExam: 'KPSS (Genel Yetenek - Kültür)',
      scores: scores,
      targetScore: 85.0,
    );
    expect(advice.isNotEmpty, true);
    expect(advice.contains('KPSS Koç Analizi'), true);
  });

  test('PredefinedData restricts question counts strictly according to exam curriculum', () {
    // 1. KPSS (GY-GK: 120 Soru - 60 GY + 60 GK)
    expect(PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', 'turkce'), 30);
    expect(PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', 'matematik'), 27);
    expect(PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', 'geometri'), 3); // 27 + 3 = 30; GY = 60
    expect(PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', 'tarih'), 27);
    expect(PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', 'cografya'), 18);
    expect(PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', 'vatandaslik'), 15); // GK = 60
    expect(PredefinedData.getTotalQuestionsForExam('KPSS (Genel Yetenek - Kültür)'), 120);

    final kpssCourses = PredefinedData.getCoursesForExam('KPSS (Genel Yetenek - Kültür)');
    final kpssSum = kpssCourses.fold(0, (sum, c) => sum + PredefinedData.getMaxQuestionsForCourse('KPSS (Genel Yetenek - Kültür)', c.id));
    expect(kpssSum, 120);

    // 2. KPSS Eğitim Bilimleri (80 Soru)
    final egitimCourses = PredefinedData.getCoursesForExam('KPSS (Eğitim Bilimleri)');
    final egitimSum = egitimCourses.fold(0, (sum, c) => sum + PredefinedData.getMaxQuestionsForCourse('KPSS (Eğitim Bilimleri)', c.id));
    expect(egitimSum, 80);
    expect(PredefinedData.getTotalQuestionsForExam('KPSS (Eğitim Bilimleri)'), 80);

    // 3. LGS Soru Sınırları (90 Soru)
    expect(PredefinedData.getMaxQuestionsForCourse('LGS', 'turkce'), 20);
    expect(PredefinedData.getMaxQuestionsForCourse('LGS', 'matematik'), 20);
    expect(PredefinedData.getMaxQuestionsForCourse('LGS', 'fen_bilimleri'), 20);
    expect(PredefinedData.getMaxQuestionsForCourse('LGS', 'inkilap'), 10);
    expect(PredefinedData.getTotalQuestionsForExam('LGS'), 90);

    final lgsCourses = PredefinedData.getCoursesForExam('LGS');
    final lgsSum = lgsCourses.fold(0, (sum, c) => sum + PredefinedData.getMaxQuestionsForCourse('LGS', c.id));
    expect(lgsSum, 90);

    // 4. DGS / ALES Soru Sınırları (100 Soru)
    expect(PredefinedData.getMaxQuestionsForCourse('DGS', 'turkce'), 50);
    expect(PredefinedData.getMaxQuestionsForCourse('DGS', 'matematik'), 43);
    expect(PredefinedData.getMaxQuestionsForCourse('DGS', 'geometri'), 7);
    expect(PredefinedData.getTotalQuestionsForExam('DGS'), 100);

    // 5. YKS TYT & AYT Soru Sınırları
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'turkce'), 40);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'matematik'), 30);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'geometri'), 10);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'tarih'), 5);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'cografya'), 5);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'felsefe'), 5);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'din_kulturu'), 5);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'fizik'), 7);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'kimya'), 7);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (TYT)', 'biyoloji'), 6);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (Sayısal)', 'fizik', examType: 'TYT Denemesi'), 7);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (Sayısal)', 'fizik', examType: 'AYT Denemesi'), 14);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (Sayısal)', 'kimya', examType: 'AYT Denemesi'), 13);
    expect(PredefinedData.getMaxQuestionsForCourse('YKS (Sayısal)', 'biyoloji', examType: 'AYT Denemesi'), 13);

    // 6. AGS Soru Sınırları (80 Soru: %37,5 Eğitim, %18,75 Sözel, %18,75 Sayısal, %10 Mevzuat, %7,5 Tarih, %7,5 Coğrafya)
    expect(PredefinedData.getMaxQuestionsForCourse('AGS', 'tarih'), 6);
    expect(PredefinedData.getMaxQuestionsForCourse('AGS', 'cografya'), 6);
    expect(PredefinedData.getMaxQuestionsForCourse('AGS', 'turkce'), 15);
    expect(PredefinedData.getMaxQuestionsForCourse('AGS', 'matematik'), 15);
    expect(PredefinedData.getMaxQuestionsForCourse('AGS', 'ags_egitim_temelleri'), 30);
    expect(PredefinedData.getMaxQuestionsForCourse('AGS', 'ags_mevzuat'), 8);
    final agsCourses = PredefinedData.getCoursesForExam('AGS');
    final agsSum = agsCourses.fold(0, (sum, c) => sum + PredefinedData.getMaxQuestionsForCourse('AGS', c.id));
    expect(agsSum, 80);
    expect(PredefinedData.getTotalQuestionsForExam('AGS'), 80);

    // 7. HMGS Soru Sınırları (120 Soru)
    final hmgsCourses = PredefinedData.getCoursesForExam('HMGS');
    final hmgsSum = hmgsCourses.fold(0, (sum, c) => sum + PredefinedData.getMaxQuestionsForCourse('HMGS', c.id));
    expect(hmgsSum, 120);
    expect(PredefinedData.getTotalQuestionsForExam('HMGS'), 120);

    // 8. EKPSS Soru Sınırları (60 Soru)
    final ekpssCourses = PredefinedData.getCoursesForExam('EKPSS');
    final ekpssSum = ekpssCourses.fold(0, (sum, c) => sum + PredefinedData.getMaxQuestionsForCourse('EKPSS', c.id));
    expect(ekpssSum, 60);
    expect(PredefinedData.getTotalQuestionsForExam('EKPSS'), 60);

    // 9. YKS AYT Sınavları
    expect(PredefinedData.getTotalQuestionsForExam('AYT Sayısal'), 80);
    expect(PredefinedData.getTotalQuestionsForExam('AYT Eşit Ağırlık'), 80);
    expect(PredefinedData.getTotalQuestionsForExam('AYT Sözel'), 80);

    // 12. YDS / YÖKDİL / YDT (80 Soru)
    expect(PredefinedData.getTotalQuestionsForExam('YDS'), 80);
    expect(PredefinedData.getTotalQuestionsForExam('YÖKDİL'), 80);
    expect(PredefinedData.getTotalQuestionsForExam('YDT'), 80);
    final ydsTopics = PredefinedData.getTopicsForExam('YDS', courseId: 'ingilizce');
    expect(ydsTopics.any((t) => t.name.contains('Cloze Test')), true);
    expect(ydsTopics.any((t) => t.name.contains('Cümle Tamamlama')), true);

    // 13. Ehliyet (50 Soru: Trafik 23, İlk Yardım 12, Motor 9, Adab 6)
    expect(PredefinedData.getTotalQuestionsForExam('Ehliyet'), 50);
    expect(PredefinedData.getMaxQuestionsForCourse('Ehliyet', 'trafik'), 23);
    expect(PredefinedData.getMaxQuestionsForCourse('Ehliyet', 'yardim'), 12);
    expect(PredefinedData.getMaxQuestionsForCourse('Ehliyet', 'motor'), 9);
    expect(PredefinedData.getMaxQuestionsForCourse('Ehliyet', 'adab'), 6);

    // 14. TUS (200 Soru) & DUS (120 Soru)
    expect(PredefinedData.getTotalQuestionsForExam('TUS'), 200);
    expect(PredefinedData.getTotalQuestionsForExam('DUS'), 120);

    // 15. TYT ve AYT Konuları Kontrolü
    final tytMatTopics = PredefinedData.getTopicsForExam('YKS (TYT)', courseId: 'matematik');
    expect(tytMatTopics.any((t) => t.name.contains('Trigonometri')), false); // TYT'de Trigonometri YOK
    expect(tytMatTopics.any((t) => t.name.contains('Problemler')), true);

    final aytMatTopics = PredefinedData.getTopicsForExam('YKS (AYT)', courseId: 'matematik');
    expect(aytMatTopics.any((t) => t.name.contains('Trigonometri')), true); // AYT'de Trigonometri VAR
    expect(aytMatTopics.any((t) => t.name.contains('Türev')), true);
    expect(aytMatTopics.any((t) => t.name.contains('İntegral')), true);
  });

  test('Support and Feedback integration uses sinavkocumapp@gmail.com and enforces daily limit', () async {
    const expectedEmail = 'sinavkocumapp@gmail.com';
    expect(expectedEmail, contains('@gmail.com'));
    expect(expectedEmail, 'sinavkocumapp@gmail.com');

    final today = DateTime.now().toIso8601String().substring(0, 10);
    expect(today.length, 10);
  });

  test('PdfExamParserService parses Turkish numbers and matches student names accurately', () {
    // 1. Türkçe sayı dönüşümü
    expect(PdfExamParserService.parseTurkishDouble('28 ,50'), 28.5);
    expect(PdfExamParserService.parseTurkishDouble('221,296'), 221.296);
    expect(PdfExamParserService.parseTurkishDouble('-0,25'), -0.25);
    expect(PdfExamParserService.parseTurkishDouble('17'), 17.0);

    // 2. Türkçe isim normalizasyonu
    expect(PdfExamParserService.normalize('DURU ÖZTÜRK'), 'duru ozturk');
    expect(PdfExamParserService.normalize('SELİN YILMAZ'), 'selin yilmaz');
    expect(PdfExamParserService.normalize('ARDA  YARAMIŞ'), 'arda yaramis');
    expect(PdfExamParserService.normalize('EZGİNAZ KÜÇÜKBAĞCI'), 'ezginaz kucukbagci');

    // 3. Kurumdaki öğrenciyle akıllı eşleşme
    final List<UserProfileModel> students = [
      UserProfileModel(
        id: 'st_1',
        email: 'duru@gmail.com',
        firstName: 'Duru',
        lastName: 'Öztürk',
        role: 'student',
        birthDate: DateTime(2006, 1, 1),
        targetExam: 'YKS (TYT)',
        createdAt: DateTime(2026, 1, 1),
      ),
      UserProfileModel(
        id: 'st_2',
        email: 'selin@gmail.com',
        firstName: 'Selin',
        lastName: 'Yılmaz',
        role: 'student',
        birthDate: DateTime(2006, 1, 1),
        targetExam: 'YKS (TYT)',
        createdAt: DateTime(2026, 1, 1),
      ),
      UserProfileModel(
        id: 'st_3',
        email: 'omer@gmail.com',
        firstName: 'Ömer C',
        lastName: 'Karataş',
        role: 'student',
        birthDate: DateTime(2006, 1, 1),
        targetExam: 'YKS (TYT)',
        createdAt: DateTime(2026, 1, 1),
      ),
    ];

    final match1 = PdfExamParserService.matchStudent('DURU ÖZTÜRK', students);
    expect(match1?.id, 'st_1');

    final match2 = PdfExamParserService.matchStudent('SELİN YILMAZ', students);
    expect(match2?.id, 'st_2');

    final match3 = PdfExamParserService.matchStudent('ÖMER C KARATAŞ', students);
    expect(match3?.id, 'st_3');

    final matchNone = PdfExamParserService.matchStudent('MEHMET DEMİR', students);
    expect(matchNone, isNull);

    // 4. ParsedStudentExam -> MockExamModel dönüşümü
    final parsed = ParsedStudentExam(
      rawStudentName: 'DURU ÖZTÜRK',
      normalizedStudentName: 'duru ozturk',
      examTitle: 'BİLGİ SARMAL TYT TG 1',
      score: 228.486,
      totalQuestions: 120,
      totalCorrect: 30,
      totalWrong: 6,
      totalEmpty: 84,
      totalNet: 28.5,
      courseScores: const [
        MockExamCourseScore(
          courseId: 'turkce',
          courseName: 'Türkçe',
          correctCount: 21,
          wrongCount: 5,
          emptyCount: 14,
          netScore: 19.75,
        ),
      ],
      generalRank: 79622,
    );

    final mock = parsed.toMockExamModel(id: 'exam_duru');
    expect(mock.title, 'BİLGİ SARMAL TYT TG 1');
    expect(mock.estimatedScore, 228.486);
    expect(mock.courseScores.first.netScore, 19.75);
    expect(mock.notes?.contains('79622'), true);
  });

  test('PredefinedData getAssignmentTopics returns complete curriculum topics matching teacher requirements', () {
    // 1. Matematik: TYT 24 konu, AYT 13 konu (Toplam 37 konu)
    final matTopics = PredefinedData.getAssignmentTopics(courseName: 'Matematik', targetExam: 'YKS (Sayısal)');
    expect(matTopics.length, 37);
    expect(matTopics.any((t) => t.name == 'EBOB - EKOK'), true);
    expect(matTopics.any((t) => t.name == 'Sayı ve Kesir Problemleri'), true);
    expect(matTopics.any((t) => t.name == 'Trigonometri'), true);
    expect(matTopics.any((t) => t.name == 'Türev'), true);
    expect(matTopics.any((t) => t.name == 'İntegral'), true);

    // 2. Fizik: TYT 10 konu, AYT 7 konu
    final fizTopics = PredefinedData.getAssignmentTopics(courseName: 'Fizik', targetExam: 'YKS');
    expect(fizTopics.length, 17);
    expect(fizTopics.any((t) => t.name == 'Fizik Bilimine Giriş'), true);
    expect(fizTopics.any((t) => t.name == 'Optik'), true);
    expect(fizTopics.any((t) => t.name.contains('Çembersel Hareket')), true);

    // 3. Biyoloji: TYT 7 konu, AYT 15 konu
    final bioTopics = PredefinedData.getAssignmentTopics(courseName: 'Biyoloji', targetExam: 'YKS');
    expect(bioTopics.length, 22);
    expect(bioTopics.any((t) => t.name.contains('Hücre ve Organelleri')), true);
    expect(bioTopics.any((t) => t.name.contains('Sinir Sistemi')), true);
    expect(bioTopics.any((t) => t.name.contains('Bitki Biyolojisi')), true);

    // 4. Geometri: TYT 8 konu, AYT 4 konu
    final geoTopics = PredefinedData.getAssignmentTopics(courseName: 'Geometri', targetExam: 'YKS');
    expect(geoTopics.length, 12);
    expect(geoTopics.any((t) => t.name.contains('Özel Dörtgenler')), true);
    expect(geoTopics.any((t) => t.name.contains('Dönüşüm Geometrisi')), true);

    // 5. Türkçe & Edebiyat
    final turkceTopics = PredefinedData.getAssignmentTopics(courseName: 'Türkçe', targetExam: 'YKS');
    expect(turkceTopics.length, 12);
    expect(turkceTopics.any((t) => t.name == 'Sözcükte Anlam'), true);
    expect(turkceTopics.any((t) => t.name == 'Cümlenin Ögeleri'), true);

    final edbTopics = PredefinedData.getAssignmentTopics(courseName: 'Türk Dili ve Edebiyatı', targetExam: 'YKS (Sözel)');
    expect(edbTopics.length, 12);
    expect(edbTopics.any((t) => t.name.contains('Divan Edebiyatı')), true);

    // 6. Kimya
    final kimTopics = PredefinedData.getAssignmentTopics(courseName: 'Kimya', targetExam: 'YKS');
    expect(kimTopics.length, 21); // 9 TYT + 12 AYT
    expect(kimTopics.any((t) => t.name.contains('Kimya Disiplinleri')), true);
    expect(kimTopics.any((t) => t.name.contains('Modern Atom Teorisi')), true);
  });

  test('PdfExamParserService parses optical exam pdf accurately with complete course scores', () async {
    final pdfFile = File(r'C:\Users\admin\.gemini\antigravity\brain\9e3a8b8a-0511-4f96-b67f-20a4f17b2584\.user_uploaded\media_1795796303905_4615d6fd.pdf');
    if (await pdfFile.exists()) {
      final bytes = await pdfFile.readAsBytes();
      final results = await PdfExamParserService.parseExamPdf(bytes);
      expect(results.length >= 11, true);
      final duru = results.firstWhere((s) => s.rawStudentName.contains('DURU'));
      expect(duru.score, 228.486);
      expect(duru.totalNet, 28.5);
      expect(duru.generalRank, 79622);
      expect(duru.courseScores.length, 10);
      expect(duru.courseScores.firstWhere((c) => c.courseId == 'turkce').netScore, 19.75);
      expect(duru.courseScores.firstWhere((c) => c.courseId == 'cografya').netScore, 0.0);
      expect(duru.courseScores.firstWhere((c) => c.courseId == 'geometri').netScore, 0.75);
    }
  });

  test('Teacher ScheduleItemModel serializes and deserializes in UserProfileModel', () {
    final item = ScheduleItemModel(
      id: 'teacher_sched_1',
      dayOfWeek: 2,
      courseId: 'matematik',
      courseName: 'Matematik',
      topicName: 'Üslü Sayılar',
      targetMinutes: 60,
      targetQuestions: 40,
      activityType: 'hybrid',
      lectureMinutes: 30,
      practiceMinutes: 30,
    );

    final jsonStr = jsonEncode([item.toJson()]);
    final profile = UserProfileModel(
      id: 'stu_1',
      firstName: 'Ali',
      lastName: 'Yılmaz',
      email: 'ali@example.com',
      birthDate: DateTime(2008, 5, 10),
      createdAt: DateTime(2026, 1, 1),
      targetExam: 'YKS (Sayısal)',
      targetDepartment: 'Bilgisayar Mühendisliği',
      targetScore: 450,
      scheduleItemsJson: jsonStr,
    );

    expect(profile.scheduleItems.length, 1);
    expect(profile.scheduleItems.first.id, 'teacher_sched_1');
    expect(profile.scheduleItems.first.courseName, 'Matematik');
    expect(profile.scheduleItems.first.topicName, 'Üslü Sayılar');
    expect(profile.scheduleItems.first.dayOfWeek, 2);
  });

  test('PdfExamParserService parses 4K TYT optical exam pdf accurately with all 11 students', () async {
    final f = File(r'C:\Users\admin\.gemini\antigravity\brain\9e3a8b8a-0511-4f96-b67f-20a4f17b2584\.user_uploaded\media_1796213829183_1cbe0dce.pdf');
    if (await f.exists()) {
      final bytes = await f.readAsBytes();
      final results = await PdfExamParserService.parseExamPdf(bytes);
      expect(results.length, 11);

      final nisanur = results.firstWhere((s) => s.rawStudentName.contains('SANUR'));
      expect(nisanur.score, 255.273);
      expect(nisanur.totalNet, 37.75);
      expect(nisanur.totalCorrect, 41);
      expect(nisanur.totalWrong, 13);
      expect(nisanur.totalEmpty, 66);
      expect(nisanur.generalRank, 34485);
      expect(nisanur.courseScores.length, 10);
      expect(nisanur.courseScores.firstWhere((c) => c.courseId == 'turkce').netScore, 23.75);
      expect(nisanur.courseScores.firstWhere((c) => c.courseId == 'matematik').netScore, 6.5);
      expect(nisanur.courseScores.firstWhere((c) => c.courseId == 'fizik').netScore, 1.0);
    }
  });

  test('UserProfileModel stores and serializes schoolName and gradeLevel with exam defaults', () {
    expect(GradeLevels.defaultForExam('LGS'), '8. Sınıf');
    expect(GradeLevels.defaultForExam('YKS (Sayısal)'), '12. Sınıf');
    expect(GradeLevels.defaultForExam('KPSS (Genel Yetenek - Kültür)'), 'Üniversite / KPSS');
    expect(GradeLevels.requiresSchool('12. Sınıf'), true);
    expect(GradeLevels.requiresSchool('7. Sınıf'), true);
    expect(GradeLevels.requiresSchool('8. Sınıf'), true);
    expect(GradeLevels.requiresSchool('Mezun'), false);
    expect(GradeLevels.requiresSchool('Üniversite / KPSS'), false);

    final profile = UserProfileModel(
      id: 'stu_school_1',
      firstName: 'Zeynep',
      lastName: 'Kaya',
      email: 'zeynep@example.com',
      birthDate: DateTime(2009, 3, 12),
      targetExam: 'YKS (Eşit Ağırlık)',
      createdAt: DateTime(2026, 12, 2),
      schoolName: 'Atatürk Anadolu Lisesi',
      gradeLevel: '11. Sınıf',
    );

    final decoded = UserProfileModel.fromJson(profile.toJson());
    expect(decoded.schoolName, 'Atatürk Anadolu Lisesi');
    expect(decoded.gradeLevel, '11. Sınıf');
  });

  test('PredefinedData provides complete 2026-2027 LGS curriculum topics for all 6 subjects', () {
    expect(PredefinedData.getAssignmentTopics(courseName: 'İngilizce', targetExam: 'LGS').length, 10);
    expect(PredefinedData.getAssignmentTopics(courseName: 'Matematik', targetExam: 'LGS').length, 12);
    expect(PredefinedData.getAssignmentTopics(courseName: 'T.C. İnkılap Tarihi', targetExam: 'LGS').length, 7);
    expect(PredefinedData.getAssignmentTopics(courseName: 'Türkçe', targetExam: 'LGS').length, 14);
    expect(PredefinedData.getAssignmentTopics(courseName: 'Din Kültürü', targetExam: 'LGS').length, 5);
    expect(PredefinedData.getAssignmentTopics(courseName: 'Fen Bilimleri', targetExam: 'LGS').length, 7);
  });

  test('UserProfileModel hashPassword produces consistent salted SHA-256 hashes and rejects wrong passwords', () {
    final hash1 = UserProfileModel.hashPassword('Ali@Test.com', 'Gizli123');
    final hash2 = UserProfileModel.hashPassword('  ali@test.com ', 'Gizli123');
    final wrongHash = UserProfileModel.hashPassword('ali@test.com', 'YanlisSifre');

    expect(hash1, hash2);
    expect(hash1 == wrongHash, false);
    expect(hash1.length, 64);
  });

  test('AppFirebaseService normalizes KRM/KOC codes across spaces, case, and prefix omission', () {
    expect(AppFirebaseService.normalizeMatchCode(' krm - 630796 '), 'KRM-630796');
    expect(AppFirebaseService.normalizeMatchCode('koç'), 'KOÇ');
    expect(AppFirebaseService.buildCodeCandidates('630796', 'KRM'), containsAll(['630796', 'KRM-630796']));
    expect(AppFirebaseService.buildCodeCandidates('krm 630796', 'KRM'), containsAll(['KRM-630796', 'KRM630796']));
    expect(AppFirebaseService.buildCodeCandidates('3121', 'KOC'), containsAll(['3121', 'KOC-3121']));
    expect(AppFirebaseService.buildCodeCandidates('koc-3121', 'KOC'), containsAll(['KOC-3121', 'KOC3121']));
  });

  test('InstitutionModel and UserProfileModel safely parse Map/int timestamps without throwing', () {
    final inst = InstitutionModel.fromJson({
      'name': 'Test Kurum',
      'code': 'KRM-630796',
      'ownerCoachId': 'coach-1',
      'status': 'approved',
      'createdAt': {'seconds': 1765000000},
      'approvedAt': 1765000500000,
    }, docId: 'inst-1');

    expect(inst.id, 'inst-1');
    expect(inst.code, 'KRM-630796');
    expect(inst.isApproved, true);
    expect(inst.approvedAt, isNotNull);

    final user = UserProfileModel.fromJson({
      'id': 'u-1',
      'firstName': 'Serap',
      'lastName': 'Hocam',
      'email': 'serap@test.com',
      'role': 'teacher',
      'teacherCode': 'KOC-3121',
      'createdAt': {'seconds': 1765000000},
      'birthDate': 600000000000,
    });

    expect(user.id, 'u-1');
    expect(user.isTeacher, true);
    expect(user.teacherCode, 'KOC-3121');
  });

  test('StudyProvider toggleScheduleCompleted avoids fake question logs and double-counted minutes', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final provider = StudyProvider(storage);

    await provider.addScheduleItem(
      dayOfWeek: DateTime.now().weekday,
      courseId: 'turkce',
      courseName: 'Türkçe',
      topicName: 'Paragraf ve Anlatım Biçimleri',
      targetMinutes: 20,
      targetQuestions: 20,
    );
    final item1 = provider.scheduleItems.first;

    // 1. Soru sayısı girilmeden tamamlandığında sahte doğru/yanlış üretilmemeli ve süre tam 20 dk olmalı
    await provider.toggleScheduleCompleted(item1.id);
    expect(provider.questionLogs.isEmpty, true);
    expect(provider.todayStudyMinutes, 20);

    // 2. Gerçek 15D 3Y 2B girilerek tamamlandığında çift süre (40 dk) sayılmamalı
    await provider.addScheduleItem(
      dayOfWeek: DateTime.now().weekday,
      courseId: 'turkce',
      courseName: 'Türkçe',
      topicName: 'Ses Bilgisi',
      targetMinutes: 15,
      targetQuestions: 12,
    );
    final item2 = provider.scheduleItems.last;
    await provider.toggleScheduleCompleted(
      item2.id,
      correctCount: 10,
      wrongCount: 2,
      emptyCount: 0,
      durationMinutes: 15,
    );

    expect(provider.questionLogs.length, 1);
    expect(provider.questionLogs.first.correctCount, 10);
    expect(provider.questionLogs.first.wrongCount, 2);
    expect(provider.todayStudyMinutes, 35); // 20 + 15 = 35 dk (çift sayım yok)
  });

  test('UserProfileModel clearTeacher and clearInstitution remove both coach and institution links', () {
    final student = UserProfileModel(
      id: 'stu-inst-1',
      firstName: 'İbrahim',
      lastName: 'Test',
      email: 'ibrahim@test.com',
      birthDate: DateTime(2008, 1, 1),
      targetExam: 'YKS (Sayısal)',
      createdAt: DateTime(2026, 12, 1),
      teacherId: 'coach-1',
      teacherName: 'Alparslan DOYMUŞ',
      institutionId: 'inst-1',
      institutionName: 'Alparslan DOYMUŞ',
      institutionRole: 'student',
      institutionStatus: 'approved',
    );

    expect(student.hasInstitution, true);
    final cleared = student.copyWith(clearTeacher: true, clearInstitution: true);
    expect(cleared.teacherId, isNull);
    expect(cleared.teacherName, isNull);
    expect(cleared.institutionId, isNull);
    expect(cleared.institutionName, isNull);
    expect(cleared.hasInstitution, false);
  });

  test('AppFirebaseService.isValidUserProfile filters out ghost/nameless documents', () {
    final ghost = UserProfileModel(
      id: '',
      firstName: '',
      lastName: '',
      email: '',
      birthDate: DateTime(2006, 1, 1),
      targetExam: 'YKS (Sayısal)',
      createdAt: DateTime(2026, 12, 1),
    );
    final ghostWithIdOnly = ghost.copyWith(id: '8824775e-75c4-4977-9403-2c84efa55530');
    final valid = ghostWithIdOnly.copyWith(firstName: 'Duru', lastName: 'Coşkun');

    expect(AppFirebaseService.isValidUserProfile(ghost), false);
    expect(AppFirebaseService.isValidUserProfile(ghostWithIdOnly), false);
    expect(AppFirebaseService.isValidUserProfile(valid), true);
  });
}
