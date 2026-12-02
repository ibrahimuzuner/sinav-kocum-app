import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../models/assignment_model.dart';
import '../../../models/coach_message_model.dart';
import '../../../models/mock_exam_model.dart';
import '../../../models/schedule_item_model.dart';
import '../../../models/user_profile_model.dart';
import '../../../providers/user_provider.dart';
import '../../../services/firebase_service.dart';
import '../../../services/pdf_report_service.dart';
import '../../../utils/formatters.dart';
import '../../mock_exams/add_mock_exam_dialog.dart';
import '../../statistics/pdf_preview_screen.dart';
import 'assignment_topic_picker.dart';
import 'pdf_exam_import_dialog.dart';

class TeacherStudentDetailModal extends StatefulWidget {
  final UserProfileModel student;
  final int initialTab;
  final VoidCallback? onUpdated;

  const TeacherStudentDetailModal({
    super.key,
    required this.student,
    this.initialTab = 0,
    this.onUpdated,
  });

  @override
  State<TeacherStudentDetailModal> createState() => _TeacherStudentDetailModalState();
}

class _TeacherStudentDetailModalState extends State<TeacherStudentDetailModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AppFirebaseService _firebaseService = AppFirebaseService();

  late List<AssignmentModel> _assignments;
  late List<CoachMessageModel> _messages;
  List<MockExamModel> _mockExams = [];
  bool _isLoadingExams = false;
  late TextEditingController _coachNoteController;
  final TextEditingController _messageController = TextEditingController();

  // Ödev ekleme formu
  final TextEditingController _courseController = TextEditingController(text: 'Matematik');
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _targetQuestionsController = TextEditingController(text: '40');
  final TextEditingController _targetMinutesController = TextEditingController(text: '60');
  DateTime _dueDate = DateTime.now().add(const Duration(days: 2));
  bool _showAddAssignmentForm = false;

  bool _isSavingNote = false;
  bool _isSavingAssignment = false;
  bool _isSendingMessage = false;
  bool _isUnlinking = false;

  // Ders programı sekmesi
  List<ScheduleItemModel> _scheduleItems = [];
  bool _isLoadingSchedule = false;
  bool _showAddScheduleForm = false;
  bool _isSavingSchedule = false;
  int _selectedScheduleDay = 1; // 1 = Pazartesi ... 7 = Pazar
  final TextEditingController _schedCourseController = TextEditingController(text: 'Matematik');
  final TextEditingController _schedTopicController = TextEditingController();
  final TextEditingController _schedMinutesController = TextEditingController(text: '60');
  final TextEditingController _schedQuestionsController = TextEditingController(text: '30');
  String _schedActivityType = 'hybrid';

  static const List<String> _quickCourses = [
    'Matematik',
    'Geometri',
    'Türkçe',
    'Türk Dili ve Edebiyatı',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'Tarih',
    'Coğrafya',
    'Felsefe & Din',
    'İngilizce',
    'Genel Tekrar',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 4),
    );
    _assignments = List<AssignmentModel>.from(widget.student.assignments);
    _messages = List<CoachMessageModel>.from(widget.student.messages);
    _mockExams = List<MockExamModel>.from(widget.student.mockExams);
    _scheduleItems = List<ScheduleItemModel>.from(widget.student.scheduleItems);
    _coachNoteController = TextEditingController(text: widget.student.coachNote ?? '');

    _loadMockExams();
    _loadScheduleItems();

    if (widget.initialTab == 3) {
      _markRead();
    }
    _tabController.addListener(() {
      if (_tabController.index == 3 && !_tabController.indexIsChanging) {
        _markRead();
      }
    });
  }

  Future<void> _loadMockExams() async {
    setState(() => _isLoadingExams = true);
    try {
      final exams = await _firebaseService.fetchStudentMockExams(widget.student.id);
      if (mounted) {
        setState(() {
          _mockExams = exams;
          _isLoadingExams = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingExams = false);
    }
  }

  void _openAddMockExamDialog([MockExamModel? exam]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddMockExamDialog(
        initialExam: exam,
        student: widget.student,
        onStudentExamSaved: (savedExam) {
          _loadMockExams();
          widget.onUpdated?.call();
        },
      ),
    );
  }

  void _confirmDeleteMockExam(MockExamModel exam) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deneme Sınavını Sil'),
        content: Text('"${exam.title}" denemesini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () async {
              Navigator.pop(ctx);
              await _firebaseService.deleteStudentMockExam(
                studentId: widget.student.id,
                examId: exam.id,
              );
              _loadMockExams();
              widget.onUpdated?.call();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Deneme sınavı başarıyla silindi.'),
                    backgroundColor: Color(0xFFEF4444),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Sil', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _markRead() async {
    final hasUnread = _messages.any((m) => !m.isFromTeacher && !m.isRead);
    if (!hasUnread) return;
    final updated = await _firebaseService.markMessagesAsRead(
      studentId: widget.student.id,
      readerRole: 'teacher',
    );
    if (updated != null && mounted) {
      setState(() => _messages = updated);
      widget.onUpdated?.call();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _coachNoteController.dispose();
    _messageController.dispose();
    _courseController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _targetQuestionsController.dispose();
    _targetMinutesController.dispose();
    _schedCourseController.dispose();
    _schedTopicController.dispose();
    _schedMinutesController.dispose();
    _schedQuestionsController.dispose();
    super.dispose();
  }

  Future<void> _loadScheduleItems() async {
    setState(() => _isLoadingSchedule = true);
    try {
      final items = await _firebaseService.fetchStudentScheduleItems(widget.student.id);
      if (mounted) {
        setState(() {
          _scheduleItems = items;
          _isLoadingSchedule = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingSchedule = false);
    }
  }

  String _resolveCourseId(String courseName) {
    final lower = courseName.trim().toLowerCase();
    if (lower.contains('matematik')) return 'matematik';
    if (lower.contains('geometri')) return 'geometri';
    if (lower.contains('edebiyat')) return 'edebiyat';
    if (lower.contains('türkçe')) return 'turkce';
    if (lower.contains('fizik')) return 'fizik';
    if (lower.contains('kimya')) return 'kimya';
    if (lower.contains('biyoloji')) return 'biyoloji';
    if (lower.contains('tarih')) return 'tarih';
    if (lower.contains('coğrafya')) return 'cografya';
    if (lower.contains('felsefe') || lower.contains('din')) return 'felsefe';
    if (lower.contains('ingilizce')) return 'ingilizce';
    return lower
        .replaceAll('ç', 'c')
        .replaceAll('ğ', 'g')
        .replaceAll('ı', 'i')
        .replaceAll('ö', 'o')
        .replaceAll('ş', 's')
        .replaceAll('ü', 'u')
        .replaceAll(RegExp(r'[^a-z0-9]'), '_');
  }

  Future<void> _submitScheduleItem() async {
    final courseName = _schedCourseController.text.trim().isEmpty
        ? 'Matematik'
        : _schedCourseController.text.trim();
    final topicName = _schedTopicController.text.trim();
    if (topicName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen listeden bir konu seçin veya konu adı yazın.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final minutes = int.tryParse(_schedMinutesController.text.trim()) ?? 60;
    final questions = int.tryParse(_schedQuestionsController.text.trim()) ?? 30;
    final lectureMin = _schedActivityType == 'practice'
        ? 0
        : (_schedActivityType == 'video' || _schedActivityType == 'review'
            ? minutes
            : (minutes ~/ 2));
    final practiceMin = minutes - lectureMin;

    setState(() => _isSavingSchedule = true);

    final newItem = ScheduleItemModel(
      id: 'teacher_${const Uuid().v4()}',
      dayOfWeek: _selectedScheduleDay,
      courseId: _resolveCourseId(courseName),
      courseName: courseName,
      topicName: topicName,
      targetMinutes: minutes,
      targetQuestions: _schedActivityType == 'video' ? 0 : questions,
      activityType: _schedActivityType,
      lectureMinutes: lectureMin,
      practiceMinutes: practiceMin,
    );

    final updated = await _firebaseService.addStudentScheduleItem(
      studentId: widget.student.id,
      item: newItem,
    );

    if (mounted) {
      setState(() => _isSavingSchedule = false);
      if (updated != null) {
        setState(() {
          _scheduleItems = updated;
          _schedTopicController.clear();
          _showAddScheduleForm = false;
        });
        widget.onUpdated?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ders programına eklendi ✓'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ders programına eklenirken bir hata oluştu.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _deleteScheduleItem(String itemId) async {
    final updated = await _firebaseService.deleteStudentScheduleItem(
      studentId: widget.student.id,
      itemId: itemId,
    );
    if (updated != null && mounted) {
      setState(() => _scheduleItems = updated);
      widget.onUpdated?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ders programı maddesi silindi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _saveCoachNote() async {
    setState(() => _isSavingNote = true);
    final ok = await _firebaseService.setStudentCoachNote(
      userId: widget.student.id,
      email: widget.student.email,
      coachNote: _coachNoteController.text.trim(),
    );
    if (mounted) {
      setState(() => _isSavingNote = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Koç tavsiyesi kaydedildi ✓' : 'Koç tavsiyesi kaydedilemedi.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: ok ? const Color(0xFF10B981) : Colors.redAccent,
        ),
      );
      if (ok) widget.onUpdated?.call();
    }
  }

  Future<void> _submitAssignment() async {
    final title = _titleController.text.trim();
    final course = _courseController.text.trim().isEmpty ? 'Genel' : _courseController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen ödev başlığı girin.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final teacher = Provider.of<UserProvider>(context, listen: false).userProfile;
    if (teacher == null) return;

    setState(() => _isSavingAssignment = true);

    final assignment = AssignmentModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      teacherId: teacher.id,
      teacherName: teacher.fullName,
      studentId: widget.student.id,
      courseName: course,
      title: title,
      description: _descController.text.trim(),
      targetQuestions: int.tryParse(_targetQuestionsController.text.trim()) ?? 0,
      targetMinutes: int.tryParse(_targetMinutesController.text.trim()) ?? 0,
      dueDate: _dueDate,
      createdAt: DateTime.now(),
    );

    final updated = await _firebaseService.addStudentAssignment(
      studentId: widget.student.id,
      assignment: assignment,
    );

    if (mounted) {
      setState(() => _isSavingAssignment = false);
      if (updated != null) {
        setState(() {
          _assignments = updated;
          _titleController.clear();
          _descController.clear();
          _showAddAssignmentForm = false;
        });
        widget.onUpdated?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ödev öğrenciye başarıyla gönderildi 📚'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF10B981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ödev kaydedilirken hata oluştu.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _deleteAssignment(String assignmentId) async {
    final updated = await _firebaseService.deleteStudentAssignment(
      studentId: widget.student.id,
      assignmentId: assignmentId,
    );
    if (updated != null && mounted) {
      setState(() => _assignments = updated);
      widget.onUpdated?.call();
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final teacher = Provider.of<UserProvider>(context, listen: false).userProfile;
    if (teacher == null) return;

    setState(() => _isSendingMessage = true);

    final msg = CoachMessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      senderId: teacher.id,
      senderName: teacher.fullName,
      senderRole: 'teacher',
      message: text,
      createdAt: DateTime.now(),
    );

    final updated = await _firebaseService.sendCoachMessage(
      studentId: widget.student.id,
      message: msg,
    );

    if (mounted) {
      setState(() => _isSendingMessage = false);
      if (updated != null) {
        setState(() {
          _messages = updated;
          _messageController.clear();
        });
        widget.onUpdated?.call();
      }
    }
  }

  Future<void> _unlinkStudent() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Öğrenciyi Listeden Çıkar'),
        content: Text(
          '${widget.student.fullName} öğrencisini sınıfınızdan çıkarmak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Çıkar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isUnlinking = true);
    final ok = await _firebaseService.unlinkStudentFromTeacher(widget.student.id);
    if (mounted) {
      setState(() => _isUnlinking = false);
      if (ok) {
        widget.onUpdated?.call();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.student.fullName} listenizden çıkarıldı.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _exportPdfReport() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final teacher = userProvider.userProfile;
    if (teacher == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kurumsal PDF raporu hazırlanıyor... 📄'),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      final pdfBytes = await PdfReportService.generateCoachStudentReportPdf(
        student: widget.student,
        coach: teacher,
        institutionName: teacher.institutionName,
        institutionLogoBase64: teacher.institutionLogoBase64,
      );

      if (!mounted) return;
      final rawName = widget.student.firstName.trim();
      final cleanName = rawName
          .replaceAll('ı', 'i')
          .replaceAll('İ', 'I')
          .replaceAll('ğ', 'g')
          .replaceAll('Ğ', 'G')
          .replaceAll('ü', 'u')
          .replaceAll('Ü', 'U')
          .replaceAll('ş', 's')
          .replaceAll('Ş', 'S')
          .replaceAll('ö', 'o')
          .replaceAll('Ö', 'O')
          .replaceAll('ç', 'c')
          .replaceAll('Ç', 'C')
          .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
      final safeName = cleanName.isEmpty ? 'Ogrenci' : cleanName;
      final fileName = 'Kocluk_Raporu_${safeName}_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf';

      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => PdfPreviewScreen(
            pdfBytes: pdfBytes,
            fileName: fileName,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF oluşturma hatası: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = widget.student.studyStats;
    final pendingCount = _assignments.where((a) => !a.isCompleted).length;
    final unreadCount = _messages.where((m) => !m.isFromTeacher && !m.isRead).length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Üst Tutamaç ve Başlık
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 14, 8),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFF4F46E5).withValues(alpha: 0.14),
                      child: Text(
                        widget.student.firstName.isNotEmpty
                            ? widget.student.firstName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4F46E5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.student.fullName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${widget.student.targetExam} • ${widget.student.targetDepartment}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : const Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.student.email.isNotEmpty)
                            Text(
                              '📧 ${widget.student.email}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white54 : const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          if ((widget.student.schoolName ?? '').isNotEmpty || (widget.student.gradeLevel ?? '').isNotEmpty)
                            Text(
                              '🏫 ${[
                                if ((widget.student.schoolName ?? '').isNotEmpty) widget.student.schoolName!,
                                if ((widget.student.gradeLevel ?? '').isNotEmpty) widget.student.gradeLevel!,
                              ].join(' • ')}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white70 : const Color(0xFF475569),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Kurumsal PDF Raporu Oluştur',
                      icon: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF4F46E5)),
                      onPressed: _exportPdfReport,
                    ),
                    if (_isUnlinking)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      IconButton(
                        tooltip: 'Öğrenciyi Çıkar',
                        onPressed: _unlinkStudent,
                        icon: const Icon(Icons.person_remove_outlined, color: Colors.redAccent),
                      ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Sekmeler
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF4F46E5),
            unselectedLabelColor: isDark ? Colors.white60 : const Color(0xFF64748B),
            indicatorColor: const Color(0xFF4F46E5),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(icon: Icon(Icons.analytics_outlined, size: 18), text: 'Çalışma'),
              Tab(
                icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
                text: _mockExams.isNotEmpty ? 'Denemeler (${_mockExams.length})' : 'Denemeler',
              ),
              Tab(
                icon: const Icon(Icons.assignment_outlined, size: 18),
                text: pendingCount > 0 ? 'Ödevler ($pendingCount)' : 'Ödevler',
              ),
              Tab(
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                text: unreadCount > 0 ? 'Mesajlar ($unreadCount)' : 'Mesajlar',
              ),
              Tab(
                icon: const Icon(Icons.calendar_month_outlined, size: 18),
                text: _scheduleItems.isNotEmpty ? 'Program (${_scheduleItems.length})' : 'Program',
              ),
            ],
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStatusTab(isDark, stats),
                _buildMockExamsTab(isDark),
                _buildAssignmentsTab(isDark),
                _buildMessagesTab(isDark),
                _buildScheduleTab(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTab(bool isDark, dynamic stats) {
    final totalHours = (stats.totalStudyMinutes / 60).toStringAsFixed(1);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Bugün Özeti
        Row(
          children: [
            Expanded(
              child: _statBox(
                isDark,
                'Bugün Süre',
                '${stats.todayStudyMinutes} dk',
                Icons.timer_rounded,
                const Color(0xFF4F46E5),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statBox(
                isDark,
                'Bugün Soru',
                '${stats.todaySolvedQuestions}',
                Icons.quiz_rounded,
                const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statBox(
                isDark,
                'Seri',
                '${stats.streakDays} Gün',
                Icons.local_fire_department_rounded,
                const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Genel Toplam & Deneme Bilgileri
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📊 Genel İstatistikler & Denemeler',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _infoRow('Toplam Çalışma Süresi', '$totalHours Saat (${stats.totalStudyMinutes} dk)'),
              _infoRow('Toplam Çözülen Soru', '${stats.totalSolvedQuestions} Soru'),
              _infoRow('Bugünkü Net', Formatters.formatNet(stats.todayNetScore)),
              _infoRow('Girilen Deneme Sayısı', '${stats.mockExamCount} Deneme'),
              if (stats.latestMockTitle != null)
                _infoRow(
                  'Son Deneme (${stats.latestMockTitle})',
                  '${Formatters.formatNet(stats.latestMockNet ?? 0)} Net',
                ),
              _infoRow('En Yüksek Deneme Neti', '${Formatters.formatNet(stats.highestMockNet)} Net'),
              _infoRow(
                'Hedef Net / Puan',
                '${widget.student.targetNet.toStringAsFixed(0)} Net • ${widget.student.targetScore.toStringAsFixed(0)} Puan',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Son Aktiviteler
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🕒 Son Çalışma Hareketleri',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (stats.recentActivities.isEmpty)
                Text(
                  'Henüz buluta senkronize edilmiş bir çalışma hareketi yok.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Colors.white60 : const Color(0xFF64748B),
                  ),
                )
              else
                ...stats.recentActivities.map<Widget>(
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
                        Expanded(child: Text(act, style: const TextStyle(fontSize: 12.5))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Sabit Koçluk Notu / Tavsiye Kartı
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF4F46E5).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF4F46E5).withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📌 Öğrenci Panosuna Koç Notu Bırak',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Bu not öğrencinin ana ekranında sabit tavsiye olarak görünür.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _coachNoteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Örn: Bu hafta her gün 25 paragraf + 30 problem çözmeyi ihmal etme!',
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSavingNote ? null : _saveCoachNote,
                  icon: _isSavingNote
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Koç Notunu Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMockExamsTab(bool isDark) {
    final highestNet = _mockExams.isEmpty
        ? 0.0
        : _mockExams.map((e) => e.totalNet).reduce((a, b) => a > b ? a : b);
    final latestExam = _mockExams.isNotEmpty ? _mockExams.first : null;

    return RefreshIndicator(
      onRefresh: _loadMockExams,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Ekle Butonu & Başlık
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🎯 Deneme Sınavları',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Öğrencinin deneme sonuçlarını buradan ekleyip takip edebilirsiniz',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (ctx) => PdfExamImportDialog(
                      registeredStudents: [widget.student],
                      onImportCompleted: () {
                        _loadMockExams();
                        widget.onUpdated?.call();
                      },
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                label: const Text('PDF Yükle', style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _openAddMockExamDialog(),
                icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                label: const Text('Deneme Ekle', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Özet İstatistik Kutuları
          Row(
            children: [
              Expanded(
                child: _statBox(
                  isDark,
                  'Toplam',
                  '${_mockExams.length}',
                  Icons.assignment_turned_in_rounded,
                  const Color(0xFF4F46E5),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statBox(
                  isDark,
                  'En Yüksek Net',
                  Formatters.formatNet(highestNet),
                  Icons.military_tech_rounded,
                  const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statBox(
                  isDark,
                  'Son Net',
                  latestExam != null ? Formatters.formatNet(latestExam.totalNet) : '-',
                  Icons.speed_rounded,
                  const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_isLoadingExams && _mockExams.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_mockExams.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_outlined,
                      color: Color(0xFF4F46E5),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Henüz Kayıtlı Deneme Sınavı Yok',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Öğrencinin çözdüğü TYT, AYT, LGS, KPSS vb. deneme sınavı sonuçlarını '
                    'yukarıdaki "Deneme Ekle" butonuna basarak girebilirsiniz. Girilen denemeler anında öğrencinin cihazına senkronize olur.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _openAddMockExamDialog(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('İlk Deneme Sınavını Gir'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF4F46E5),
                      side: const BorderSide(color: Color(0xFF4F46E5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            )
          else
            ..._mockExams.map((exam) => _buildMockExamCard(isDark, exam)),
        ],
      ),
    );
  }

  Widget _buildMockExamCard(bool isDark, MockExamModel exam) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          Formatters.formatDateTurkish(exam.date),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4F46E5).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            exam.examType,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4F46E5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${Formatters.formatNet(exam.totalNet)} Net',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              children: [
                if (exam.estimatedScore != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '~${exam.estimatedScore!.toStringAsFixed(1)} Puan',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8B5CF6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  '${exam.totalCorrect}D  ${exam.totalWrong}Y  ${exam.totalEmpty}B',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF4F46E5)),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Düzenle',
                  onPressed: () => _openAddMockExamDialog(exam),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Sil',
                  onPressed: () => _confirmDeleteMockExam(exam),
                ),
              ],
            ),
          ),
          children: [
            const Divider(height: 16),
            // Dersler Listesi
            if (exam.courseScores.isNotEmpty) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ders Bazlı Netler & Doğru-Yanlış:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              ...exam.courseScores.map((score) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          score.courseName,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        '${score.correctCount}D ${score.wrongCount}Y ${score.emptyCount}B',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        constraints: const BoxConstraints(minWidth: 55),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${Formatters.formatNet(score.netScore)} Net',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4F46E5),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],

            if (exam.coachAdvice != null && exam.coachAdvice!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Color(0xFF8B5CF6), size: 14),
                        SizedBox(width: 5),
                        Text(
                          'Yapay Zeka Koç Tavsiyesi & Analizi',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exam.coachAdvice!,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : const Color(0xFF334155),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (exam.notes != null && exam.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Not: ${exam.notes!}',
                  style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentsTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ElevatedButton.icon(
          onPressed: () => setState(() => _showAddAssignmentForm = !_showAddAssignmentForm),
          style: ElevatedButton.styleFrom(
            backgroundColor: _showAddAssignmentForm ? Colors.grey : const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: Icon(_showAddAssignmentForm ? Icons.close_rounded : Icons.add_task_rounded),
          label: Text(_showAddAssignmentForm ? 'Formu Kapat' : 'Yeni Ödev / Görev Ver'),
        ),
        if (_showAddAssignmentForm) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF4F46E5).withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ders Seç veya Yaz', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _quickCourses.map((c) {
                    final selected = _courseController.text == c;
                    return ChoiceChip(
                      label: Text(c, style: const TextStyle(fontSize: 11)),
                      selected: selected,
                      onSelected: (_) => setState(() => _courseController.text = c),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _courseController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Ders Adı',
                    prefixIcon: Icon(Icons.book_outlined),
                  ),
                ),
                const SizedBox(height: 6),
                AssignmentTopicPicker(
                  courseName: _courseController.text.trim().isEmpty ? 'Matematik' : _courseController.text.trim(),
                  targetExam: widget.student.targetExam,
                  selectedTopic: _titleController.text.trim(),
                  onTopicSelected: (topicName) {
                    setState(() {
                      _titleController.text = topicName;
                    });
                  },
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Ödev Başlığı *',
                    hintText: 'Örn: Üslü Sayılar Test 1-4',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama / Yönerge (İsteğe Bağlı)',
                    hintText: 'Yanlış soruların çözümlerini videodan izle...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _targetQuestionsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Hedef Soru',
                          prefixIcon: Icon(Icons.quiz_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _targetMinutesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Hedef Süre (dk)',
                          prefixIcon: Icon(Icons.timer_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dueDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 180)),
                    );
                    if (picked != null) setState(() => _dueDate = picked);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_rounded, size: 18, color: Color(0xFF4F46E5)),
                        const SizedBox(width: 8),
                        Text('Son Teslim Tarihi: ${Formatters.formatDateTurkish(_dueDate)}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSavingAssignment ? null : _submitAssignment,
                    icon: _isSavingAssignment
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded),
                    label: const Text('Ödevi Öğrenciye Gönder'),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_assignments.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'Bu öğrenciye henüz ödev verilmemiş.',
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                ),
              ),
            ),
          )
        else
          ..._assignments.map((a) {
            final statusColor = a.isCompleted
                ? const Color(0xFF10B981)
                : (a.isOverdue ? Colors.redAccent : const Color(0xFFF59E0B));
            final statusText = a.isCompleted
                ? 'Tamamlandı ✓'
                : (a.isOverdue ? 'Gecikti' : 'Bekliyor');
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          a.courseName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4F46E5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Ödevi Sil',
                        onPressed: () => _deleteAssignment(a.id),
                        icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Colors.redAccent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    a.title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      decoration: a.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (a.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      a.description,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? Colors.white70 : const Color(0xFF475569),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: [
                      if (a.targetQuestions > 0)
                        Text('🎯 ${a.targetQuestions} Soru', style: const TextStyle(fontSize: 11.5)),
                      if (a.targetMinutes > 0)
                        Text('⏱️ ${a.targetMinutes} Dk', style: const TextStyle(fontSize: 11.5)),
                      Text(
                        '📅 Son: ${Formatters.formatDateTurkish(a.dueDate)}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      if (a.teacherName.isNotEmpty)
                        Text(
                          '👨‍🏫 Koç: ${a.teacherName}',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF4F46E5)),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildMessagesTab(bool isDark) {
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      '${widget.student.firstName} ile henüz mesajlaşma yok. İlk mesajı aşağıdan gönderebilirsin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final isMine = msg.isFromTeacher;
                    return Align(
                      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.72,
                        ),
                        decoration: BoxDecoration(
                          color: isMine
                              ? const Color(0xFF4F46E5)
                              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            if (msg.isFromTeacher && msg.senderName.isNotEmpty) ...[
                              Text(
                                msg.senderName,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: isMine ? Colors.white70 : const Color(0xFF4F46E5),
                                ),
                              ),
                              const SizedBox(height: 2),
                            ],
                            Text(
                              msg.message,
                              style: TextStyle(
                                color: isMine
                                    ? Colors.white
                                    : (isDark ? Colors.white : const Color(0xFF0F172A)),
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${msg.createdAt.hour.toString().padLeft(2, '0')}:${msg.createdAt.minute.toString().padLeft(2, '0')} • ${Formatters.formatDateTurkish(msg.createdAt)}',
                              style: TextStyle(
                                fontSize: 10,
                                color: isMine ? Colors.white70 : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              border: Border(
                top: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'Öğrenciye mesaj yaz...',
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _isSendingMessage ? null : _sendMessage,
                  style: IconButton.styleFrom(backgroundColor: const Color(0xFF4F46E5)),
                  icon: _isSendingMessage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _dayName(int dayOfWeek) {
    const names = {
      1: 'Pazartesi',
      2: 'Salı',
      3: 'Çarşamba',
      4: 'Perşembe',
      5: 'Cuma',
      6: 'Cumartesi',
      7: 'Pazar',
    };
    return names[dayOfWeek] ?? 'Pazartesi';
  }

  String _activityLabel(String type) {
    switch (type) {
      case 'practice':
        return 'Soru Çözümü';
      case 'video':
        return 'Video İzleme';
      case 'review':
        return 'Konu Tekrarı';
      case 'lecture':
        return 'Konu Anlatımı';
      default:
        return 'Video + Soru';
    }
  }

  Widget _buildScheduleTab(bool isDark) {
    final Map<int, List<ScheduleItemModel>> grouped = {};
    for (final item in _scheduleItems) {
      grouped.putIfAbsent(item.dayOfWeek, () => []).add(item);
    }
    final sortedDays = grouped.keys.toList()..sort();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ElevatedButton.icon(
          onPressed: () => setState(() => _showAddScheduleForm = !_showAddScheduleForm),
          style: ElevatedButton.styleFrom(
            backgroundColor: _showAddScheduleForm ? Colors.grey : const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: Icon(_showAddScheduleForm ? Icons.close_rounded : Icons.calendar_today_rounded),
          label: Text(_showAddScheduleForm ? 'Formu Kapat' : 'Ders Programına Konu Ekle'),
        ),
        if (_showAddScheduleForm) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF4F46E5).withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gün Seçin', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(7, (idx) {
                    final day = idx + 1;
                    return ChoiceChip(
                      label: Text(_dayName(day), style: const TextStyle(fontSize: 11)),
                      selected: _selectedScheduleDay == day,
                      onSelected: (_) => setState(() => _selectedScheduleDay = day),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                const Text('Ders Seç veya Yaz', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _quickCourses.map((c) {
                    final selected = _schedCourseController.text == c;
                    return ChoiceChip(
                      label: Text(c, style: const TextStyle(fontSize: 11)),
                      selected: selected,
                      onSelected: (_) => setState(() => _schedCourseController.text = c),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _schedCourseController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Ders Adı',
                    prefixIcon: Icon(Icons.book_outlined),
                  ),
                ),
                const SizedBox(height: 6),
                AssignmentTopicPicker(
                  courseName: _schedCourseController.text.trim().isEmpty
                      ? 'Matematik'
                      : _schedCourseController.text.trim(),
                  targetExam: widget.student.targetExam,
                  selectedTopic: _schedTopicController.text.trim(),
                  onTopicSelected: (topicName) {
                    setState(() {
                      _schedTopicController.text = topicName;
                    });
                  },
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _schedTopicController,
                  decoration: const InputDecoration(
                    labelText: 'Konu Adı *',
                    hintText: 'Listeden seçin veya elle yazın...',
                    prefixIcon: Icon(Icons.topic_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Çalışma Türü', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry in const {
                      'hybrid': 'Video + Soru',
                      'practice': 'Soru Çözümü',
                      'video': 'Video İzleme',
                      'review': 'Konu Tekrarı',
                    }.entries)
                      ChoiceChip(
                        label: Text(entry.value, style: const TextStyle(fontSize: 11)),
                        selected: _schedActivityType == entry.key,
                        onSelected: (_) => setState(() => _schedActivityType = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _schedMinutesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Hedef Süre (dk)',
                          prefixIcon: Icon(Icons.timer_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _schedQuestionsController,
                        keyboardType: TextInputType.number,
                        enabled: _schedActivityType != 'video',
                        decoration: const InputDecoration(
                          labelText: 'Hedef Soru',
                          prefixIcon: Icon(Icons.quiz_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSavingSchedule ? null : _submitScheduleItem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: _isSavingSchedule
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check_rounded),
                    label: const Text('Programa Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_isLoadingSchedule)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_scheduleItems.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'Bu öğrencinin ders programında henüz kayıtlı ders yok.\nYukarıdan ders ve konu seçerek ekleyebilirsiniz.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                ),
              ),
            ),
          )
        else
          ...sortedDays.map((day) {
            final dayItems = grouped[day]!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.today_rounded, size: 16, color: Color(0xFF4F46E5)),
                      const SizedBox(width: 6),
                      Text(
                        _dayName(day),
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${dayItems.length} ders)',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Colors.white54 : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                ...dayItems.map((item) {
                  final statusColor = item.isCompleted ? const Color(0xFF10B981) : const Color(0xFF4F46E5);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.courseName,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4F46E5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.isCompleted ? 'Tamamlandı ✓' : _activityLabel(item.activityType),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.topicName,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${item.targetMinutes} dk${item.targetQuestions > 0 ? ' • ${item.targetQuestions} soru' : ''}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Programdan Kaldır',
                          onPressed: () => _deleteScheduleItem(item.id),
                          icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Colors.redAccent),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          }),
      ],
    );
  }

  Widget _statBox(bool isDark, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white70 : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: Colors.grey)),
          ),
          Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
