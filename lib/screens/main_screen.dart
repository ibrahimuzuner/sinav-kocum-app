import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_profile_model.dart';
import '../providers/timer_provider.dart';
import '../providers/user_provider.dart';
import '../providers/study_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'timer/timer_screen.dart';
import 'questions/question_tracker_screen.dart';
import 'schedule/schedule_screen.dart';
import 'statistics/statistics_screen.dart';
import 'settings/settings_screen.dart';
import 'teacher/teacher_dashboard_screen.dart';
import 'teacher/teacher_assignments_screen.dart';
import 'teacher/teacher_messages_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  int _teacherRefreshTrigger = 0;
  bool _hasCheckedSchoolPrompt = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final userProvider = context.read<UserProvider>();
        if (userProvider.targetExam.isNotEmpty) {
          context.read<StudyProvider>().setCurrentExam(userProvider.targetExam);
        }
        await userProvider.syncCloudUserData();
        if (mounted) {
          _checkSchoolAndGradeOnStart();
        }
      }
    });
  }

  Future<void> _checkSchoolAndGradeOnStart() async {
    if (_hasCheckedSchoolPrompt) return;
    _hasCheckedSchoolPrompt = true;

    final userProvider = context.read<UserProvider>();
    final profile = userProvider.userProfile;
    if (profile == null || profile.isTeacher) return;

    final missingGrade = (profile.gradeLevel ?? '').trim().isEmpty;
    final needsSchool = GradeLevels.requiresSchool(
      missingGrade ? GradeLevels.defaultForExam(profile.targetExam) : profile.gradeLevel,
    );
    final missingSchool = needsSchool && (profile.schoolName ?? '').trim().isEmpty;
    if (!missingSchool && !missingGrade) return;

    final schoolController = TextEditingController(text: profile.schoolName ?? '');
    String selectedGrade = (profile.gradeLevel != null &&
            GradeLevels.availableGrades.contains(profile.gradeLevel))
        ? profile.gradeLevel!
        : GradeLevels.defaultForExam(profile.targetExam);
    String selectedExam = ExamTypes.availableExams.contains(profile.targetExam)
        ? profile.targetExam
        : ExamTypes.availableExams.first;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final showSchoolField = GradeLevels.requiresSchool(selectedGrade);
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              title: const Row(
                children: [
                  Icon(Icons.school_rounded, color: Color(0xFF4F46E5)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Sınav ve Sınıf Bilgilerin',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showSchoolField
                          ? 'Çalışmaya başlamadan önce hedef sınavını, sınıfını ve okulunu seç.'
                          : 'Çalışmaya başlamadan önce hedef sınavını ve eğitim durumunu seç.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? Colors.white70 : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Hedef Sınav', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedExam,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: ExamTypes.availableExams
                          .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedExam = val;
                            selectedGrade = GradeLevels.defaultForExam(val);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Sınıf / Eğitim Durumu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: GradeLevels.availableGrades.map((grade) {
                        final isSel = selectedGrade == grade;
                        return ChoiceChip(
                          label: Text(grade, style: const TextStyle(fontSize: 11.5)),
                          selected: isSel,
                          selectedColor: const Color(0xFF4F46E5),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSel ? Colors.white : null,
                          ),
                          onSelected: (_) => setDialogState(() => selectedGrade = grade),
                        );
                      }).toList(),
                    ),
                    if (showSchoolField) ...[
                      const SizedBox(height: 12),
                      const Text('Okuduğun Okul *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: schoolController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Örn: Atatürk Anadolu Lisesi',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final school = schoolController.text.trim();
                    if (showSchoolField && school.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('Lütfen okuduğun okulun adını gir.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    final updated = profile.copyWith(
                      targetExam: selectedExam,
                      schoolName: showSchoolField ? school : (school.isNotEmpty ? school : ''),
                      gradeLevel: selectedGrade,
                    );
                    await userProvider.updateProfile(updated);
                    if (mounted) {
                      context.read<StudyProvider>().setCurrentExam(selectedExam);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Kaydet ve Başla'),
                ),
              ],
            );
          },
        );
      },
    );
    schoolController.dispose();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Uygulama arka plandan ön plana geldiğinde sayacı gerçek saatle eşitle ve bulut verilerini tazele
      if (mounted) {
        context.read<TimerProvider>().syncTimeWithClock();
        context.read<UserProvider>().syncCloudUserData();
      }
    }
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
      _teacherRefreshTrigger++;
    });
  }

  void _bumpTeacherRefresh() {
    if (mounted) {
      setState(() => _teacherRefreshTrigger++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = context.watch<UserProvider>().isTeacher;

    final screens = isTeacher
        ? [
            TeacherDashboardScreen(
              refreshTrigger: _teacherRefreshTrigger,
              onDataChanged: _bumpTeacherRefresh,
            ),
            TeacherAssignmentsScreen(
              refreshTrigger: _teacherRefreshTrigger,
              onDataChanged: _bumpTeacherRefresh,
            ),
            TeacherMessagesScreen(
              refreshTrigger: _teacherRefreshTrigger,
              onDataChanged: _bumpTeacherRefresh,
            ),
          ]
        : [
            DashboardScreen(onNavigateTab: _onTabSelected),
            const TimerScreen(),
            const QuestionTrackerScreen(),
            const ScheduleScreen(),
            const StatisticsScreen(),
          ];

    final safeIndex = _currentIndex >= screens.length ? 0 : _currentIndex;

    final navItems = isTeacher
        ? const [
            BottomNavigationBarItem(
              icon: Icon(Icons.groups_outlined),
              activeIcon: Icon(Icons.groups_rounded),
              label: 'Öğrencilerim',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment_rounded),
              label: 'Ödevler',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.forum_outlined),
              activeIcon: Icon(Icons.forum_rounded),
              label: 'Mesajlar',
            ),
          ]
        : const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Ana Sayfa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timer_outlined),
              activeIcon: Icon(Icons.timer_rounded),
              label: 'Sayaç',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment_rounded),
              label: 'Soru Takip',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Program',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'İstatistik',
            ),
          ];

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        items: navItems,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniEndTop,
      floatingActionButton: safeIndex == 0
          ? Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FloatingActionButton.small(
                heroTag: 'settings_btn',
                tooltip: 'Ayarlar',
                elevation: 0,
                backgroundColor: Theme.of(context).cardTheme.color,
                foregroundColor: Theme.of(context).iconTheme.color,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (ctx) => const SettingsScreen()),
                  );
                },
                child: const Icon(Icons.settings_outlined, size: 20),
              ),
            )
          : null,
    );
  }
}
