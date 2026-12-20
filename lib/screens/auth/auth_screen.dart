import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_profile_model.dart';
import '../../providers/settings_provider.dart';
import '../../providers/study_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/target_departments_data.dart';
import '../../utils/email_validator.dart';
import '../../utils/formatters.dart';
import '../../utils/turkey_cities.dart';
import '../../services/social_auth_service.dart';
import 'widgets/social_auth_dialog.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  int _tabIndex = 0; // 0: Giriş Yap, 1: Kayıt Ol

  // Login Form
  final _loginFormKey = GlobalKey<FormState>();
  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController = TextEditingController();
  bool _loginObscurePassword = true;
  bool _isLoggingIn = false;

  // Register Form
  final _registerFormKey = GlobalKey<FormState>();
  final TextEditingController _regFullNameController = TextEditingController();
  final TextEditingController _regEmailController = TextEditingController();
  final TextEditingController _regPasswordController = TextEditingController();
  final TextEditingController _regTeacherCodeController = TextEditingController();
  final TextEditingController _teacherSpecialtyController = TextEditingController();
  final TextEditingController _regSchoolController = TextEditingController();
  String _selectedGradeLevel = '12. Sınıf';
  String _selectedCity = 'Ankara';
  bool _regObscurePassword = true;
  String _selectedRole = 'student'; // 'student' veya 'teacher'
  bool _isRegistering = false;

  DateTime _birthDate = DateTime(2007, 6, 15);
  String _selectedExam = ExamTypes.availableExams.first;
  int _dailyTargetHours = 3;
  late String _selectedDepartment;
  late double _targetScore;
  late double _targetNet;
  final TextEditingController _customDepartmentController = TextEditingController();
  bool _isCustomDepartment = false;

  @override
  void initState() {
    super.initState();
    _applyDefaultDepartmentForExam(_selectedExam);
  }

  void _applyDefaultDepartmentForExam(String exam) {
    final def = TargetDepartmentsData.getDefaultDepartmentForExam(exam);
    _selectedDepartment = def.name;
    _targetScore = def.baseScore;
    _targetNet = def.targetNet;
    _dailyTargetHours = def.recommendedHours;
    _isCustomDepartment = false;
    _customDepartmentController.text = '';
    _selectedGradeLevel = GradeLevels.defaultForExam(exam);
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regFullNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regTeacherCodeController.dispose();
    _teacherSpecialtyController.dispose();
    _regSchoolController.dispose();
    _customDepartmentController.dispose();
    super.dispose();
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(text: _loginEmailController.text.trim());
    bool isSending = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Şifre Sıfırlama', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kayıtlı e-posta adresinizi girin, şifre sıfırlama bağlantısı gönderelim.',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-Posta Adresi',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSending ? null : () => Navigator.pop(ctx),
                  child: const Text('Vazgeç'),
                ),
                ElevatedButton(
                  onPressed: isSending
                      ? null
                      : () async {
                          final mail = resetEmailController.text.trim();
                          if (!EmailValidator.isValid(mail)) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('Lütfen geçerli bir e-posta adresi girin.')),
                            );
                            return;
                          }
                          setDialogState(() => isSending = true);
                          final err = await context.read<UserProvider>().sendPasswordResetEmail(mail);
                          if (!ctx.mounted) return;
                          setDialogState(() => isSending = false);
                          Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  err ?? 'Şifre sıfırlama bağlantısı $mail adresine gönderildi.',
                                ),
                                backgroundColor: err == null ? const Color(0xFF10B981) : Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                  child: isSending
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Gönder'),
                ),
              ],
            );
          },
        );
      },
    );
    resetEmailController.dispose();
  }

  int get _calculatedAge {
    final now = DateTime.now();
    int age = now.year - _birthDate.year;
    if (now.month < _birthDate.month ||
        (now.month == _birthDate.month && now.day < _birthDate.day)) {
      age--;
    }
    return age;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // Güvenlik güncellemesi sonrası yeniden giriş uyarısı
              Builder(builder: (context) {
                final msg = Provider.of<UserProvider>(context).sessionMessage;
                if (msg == null) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFA5B4FC)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lock_outline_rounded, color: Color(0xFF4F46E5), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          msg,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF312E81), height: 1.35),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Logo & Başlık
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4F46E5).withValues(alpha: 0.22),
                            blurRadius: 28,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    Image.asset(
                      'assets/icon/app_icon.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Center(
                          child: Text('🎓', style: TextStyle(fontSize: 48)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Center(
                child: Column(
                  children: [
                    const Text(
                      'Sınav Koçun 🎓',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _tabIndex == 0
                          ? 'Ders çalışma yolculuğuna kaldığın yerden devam et'
                          : 'Sana özel akıllı çalışma programı ve hedef takibi oluştur',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Giriş Yap / Kayıt Ol Sekmesi
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabBtn('Giriş Yap', 0),
                    ),
                    Expanded(
                      child: _buildTabBtn('Kayıt Ol', 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // FORM ALANI
              if (_tabIndex == 0) _buildLoginForm(isDark) else _buildRegisterForm(isDark),

              const SizedBox(height: 24),

              // SOSYAL GİRİŞ BUTONLARI (APPLE & GOOGLE)
              // Yalnızca gerçekten çalışan platformlarda gösterilir
              if (SocialAuthService.googleSignInSupported || SocialAuthService.appleSignInSupported) ...[
                _buildSocialDivider(),
                const SizedBox(height: 20),
                _buildSocialButtons(context, isDark),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBtn(String label, int index) {
    final isSelected = _tabIndex == index;
    return InkWell(
      onTap: () => setState(() => _tabIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF94A3B8),
            ),
          ),
        ),
      ),
    );
  }

  // --- GİRİŞ YAP FORMU ---
  Widget _buildLoginForm(bool isDark) {
    return AutofillGroup(
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('E-Posta Adresi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _loginEmailController,
              keyboardType: TextInputType.emailAddress,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              autofillHints: const [AutofillHints.email, AutofillHints.username],
              decoration: const InputDecoration(
                hintText: 'ornek@email.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) => EmailValidator.validate(v),
            ),
            const SizedBox(height: 16),

            const Text('Şifre', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _loginPasswordController,
              obscureText: _loginObscurePassword,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                hintText: '••••••••',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _loginObscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _loginObscurePassword = !_loginObscurePassword),
                ),
              ),
              validator: (v) {
                if (v == null || v.length < 4) {
                  return 'Şifrenizi girin';
                }
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _showForgotPasswordDialog,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Şifremi Unuttum?',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Giriş Yap Butonu
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoggingIn
                    ? null
                    : () async {
                        if (_loginFormKey.currentState!.validate()) {
                          setState(() => _isLoggingIn = true);
                          final userProvider = Provider.of<UserProvider>(context, listen: false);
                          final success = await userProvider.loginWithEmail(
                            email: _loginEmailController.text.trim(),
                            password: _loginPasswordController.text,
                          );
                          if (!mounted) return;
                          setState(() => _isLoggingIn = false);

                          if (!success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  userProvider.lastLoginMessage ??
                                      'E-posta adresi veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.',
                                ),
                                duration: Duration(seconds: userProvider.lastLoginMessage != null ? 8 : 4),
                                backgroundColor: userProvider.lastLoginMessage != null
                                    ? const Color(0xFF4F46E5)
                                    : Colors.red.shade700,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          } else {
                            final targetExam = userProvider.targetExam;
                            if (targetExam.isNotEmpty) {
                              context.read<StudyProvider>().setCurrentExam(targetExam);
                            }
                            context.read<StudyProvider>().syncAllFromCloud(profile: userProvider.userProfile);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: _isLoggingIn
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text('E-Posta ile Giriş Yap', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- KAYIT OL FORMU ---
  Widget _buildRegisterForm(bool isDark) {
    final isTeacher = _selectedRole == 'teacher';

    return AutofillGroup(
      child: Form(
        key: _registerFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HESAP TÜRÜ SEÇİMİ (ÖĞRENCİ / ÖĞRETMEN)
            const Text('Hesap Türü Seçin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedRole = 'student'),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        color: !isTeacher
                            ? const Color(0xFF4F46E5).withValues(alpha: 0.12)
                            : (isDark ? const Color(0xFF1E293B) : Colors.white),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: !isTeacher
                              ? const Color(0xFF4F46E5)
                              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                          width: !isTeacher ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text('🎓', style: TextStyle(fontSize: 22)),
                          const SizedBox(height: 4),
                          Text(
                            'Öğrenciyim',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: !isTeacher ? const Color(0xFF4F46E5) : null,
                            ),
                          ),
                          Text(
                            'Çalışma & Net Takibi',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedRole = 'teacher'),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        color: isTeacher
                            ? const Color(0xFF0EA5E9).withValues(alpha: 0.12)
                            : (isDark ? const Color(0xFF1E293B) : Colors.white),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isTeacher
                              ? const Color(0xFF0EA5E9)
                              : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                          width: isTeacher ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text('👨‍🏫', style: TextStyle(fontSize: 22)),
                          const SizedBox(height: 4),
                          Text(
                            'Öğretmen / Koçum',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isTeacher ? const Color(0xFF0EA5E9) : null,
                            ),
                          ),
                          Text(
                            'Öğrenci Takip & Ödev',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Ad Soyad
            const Text('Adınız Soyadınız', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _regFullNameController,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(
                hintText: 'Adınız Soyadınız',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Lütfen adınızı ve soyadınızı girin';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // E-posta
            const Text('E-Posta Adresi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _regEmailController,
              keyboardType: TextInputType.emailAddress,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                hintText: 'ogrenci@email.com',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) => EmailValidator.validate(v),
            ),
            const SizedBox(height: 14),

            // Şifre
            const Text('Şifre', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _regPasswordController,
              obscureText: _regObscurePassword,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                hintText: 'En az 6 karakter',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _regObscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _regObscurePassword = !_regObscurePassword),
                ),
              ),
              validator: (v) {
                if (v == null || v.length < 6) {
                  return 'Şifre en az 6 karakter olmalı';
                }
                return null;
              },
            ),
          const SizedBox(height: 14),

          // Doğum Tarihi
          const Text('Doğum Tarihi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _birthDate,
                firstDate: DateTime(1970),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _birthDate = picked);
              }
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cake_outlined, color: Color(0xFF4F46E5), size: 20),
                      const SizedBox(width: 12),
                      Text(
                        Formatters.formatDateTurkish(_birthDate),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$_calculatedAge Yaşında',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (isTeacher) ...[
            // ÖĞRETMEN / KOÇ İÇİN BRANŞ VE BİLGİ ALANI
            const Text('Branş / Koçluk Uzmanlık Alanı', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _teacherSpecialtyController,
              decoration: const InputDecoration(
                hintText: 'Örn: YKS Matematik Koçu, LGS Rehberlik, Genel Koç',
                prefixIcon: Icon(Icons.school_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF0EA5E9).withValues(alpha: 0.3)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '👨‍🏫 Öğretmen Hesabı Neler Kazandırır?',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0284C7)),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '• Kendi Öğretmen Koç Kodun otomatik oluşturulur.\n'
                    '• Altına sınırsız öğrenci ekleyebilirsin.\n'
                    '• Öğrencilerinin günlük çalışma sürelerini, çözdüğü soruları ve denemelerini takip edebilirsin.\n'
                    '• Tek tıkla ödev verebilir ve mesaj gönderebilirsin.',
                    style: TextStyle(fontSize: 11.5, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // 📍 ŞEHİR (81 İL) SEÇİMİ — Canlı Türkiye Haritası için ortak
          const Text('Bulunduğun Şehir', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCity,
                isExpanded: true,
                items: TurkeyCities.all.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCity = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (!isTeacher) ...[
            // Hedef Sınav
            const Text('Hedeflediğin Sınav', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedExam,
                  isExpanded: true,
                  items: ExamTypes.availableExams.map((exam) {
                    return DropdownMenuItem(
                      value: exam,
                      child: Text(exam, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedExam = val;
                        _applyDefaultDepartmentForExam(val);
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 🏫 SINIF VE OKUL SEÇİMİ
            const Text('Kaçıncı Sınıfsın?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: GradeLevels.availableGrades.map((grade) {
                final isSelected = _selectedGradeLevel == grade;
                return ChoiceChip(
                  label: Text(grade),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedGradeLevel = grade),
                  selectedColor: const Color(0xFF4F46E5),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isSelected ? Colors.white : null,
                  ),
                );
              }).toList(),
            ),
            if (GradeLevels.requiresSchool(_selectedGradeLevel)) ...[
              const SizedBox(height: 14),
              const Text('Okuduğun Okul', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _regSchoolController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Örn: Atatürk Anadolu Lisesi',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                validator: (v) {
                  if (!isTeacher &&
                      GradeLevels.requiresSchool(_selectedGradeLevel) &&
                      (v == null || v.trim().isEmpty)) {
                    return 'Lütfen okul adını yazın';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 14),

            // 🎯 HEDEF BÖLÜM / PROGRAM SEÇİMİ
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Hedeflediğin Bölüm / Program', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Text(
                  '${_targetScore.toInt()} Puan Hedefi',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _isCustomDepartment ? 'custom_dep' : _selectedDepartment,
                  isExpanded: true,
                  items: [
                    ...TargetDepartmentsData.getDepartmentsForExam(_selectedExam).map((dep) {
                      return DropdownMenuItem<String>(
                        value: dep.name,
                        child: Text(
                          '${dep.name} (${dep.baseScore.toInt()} Puan)',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                    DropdownMenuItem<String>(
                      value: 'custom_dep',
                      child: Text(
                        '✏️ Diğer / Kendi Hedefimi Belirle',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4F46E5), fontSize: 13),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    if (val == 'custom_dep') {
                      setState(() {
                        _isCustomDepartment = true;
                      });
                    } else {
                      final found = TargetDepartmentsData.findDepartmentByName(val);
                      setState(() {
                        _isCustomDepartment = false;
                        _selectedDepartment = val;
                        if (found != null) {
                          _targetScore = found.baseScore;
                          _targetNet = found.targetNet;
                          _dailyTargetHours = found.recommendedHours;
                        }
                      });
                    }
                  },
                ),
              ),
            ),
            if (_isCustomDepartment) ...[
              const SizedBox(height: 10),
              TextFormField(
                controller: _customDepartmentController,
                decoration: const InputDecoration(
                  hintText: 'Bölüm veya hedef adı (Örn: Havacılık Yönetimi)',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
                validator: (v) {
                  if (!isTeacher && _isCustomDepartment && (v == null || v.trim().isEmpty)) {
                    return 'Lütfen hedef bölümünüzü yazın';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 12),

            // 🤖 YAPAY ZEKA HEDEF & PUAN KARTI
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF4F46E5).withValues(alpha: 0.12),
                    const Color(0xFF6366F1).withValues(alpha: 0.06),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF4F46E5).withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Yapay Zeka Taban Puan & Net Hedefi',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Hedef Puan', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                              const SizedBox(height: 2),
                              Text(
                                '${_targetScore.toInt()} Puan',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Gereken Net', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                              const SizedBox(height: 2),
                              Text(
                                '~${_targetNet.toStringAsFixed(1)} Net',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Önerilen', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                              const SizedBox(height: 2),
                              Text(
                                '$_dailyTargetHours Sa/Gün',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '💡 Yapay zeka, bu taban puanı kazanman için zayıf olduğun dersleri önceliklendirip haftalık çalışma programını bu hedefe göre hazırlar.',
                    style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Günlük Hedef Çalışma Süresi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Günlük Hedef Çalışma Süren', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Text('$_dailyTargetHours Saat / Gün', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [2, 3, 4, 5, 6, 7].map((hours) {
                final isSelected = _dailyTargetHours == hours;
                return ChoiceChip(
                  label: Text('$hours Saat'),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _dailyTargetHours = hours),
                  selectedColor: const Color(0xFF4F46E5),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isSelected ? Colors.white : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Opsiyonel Öğretmen Kodu
            const Text('Öğretmen / Koç Kodu (Varsa)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _regTeacherCodeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'Örn: KOC-4829 (İsteğe bağlı)',
                prefixIcon: Icon(Icons.qr_code_rounded),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Kayıt Butonu
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isRegistering
                  ? null
                  : () async {
                      if (_registerFormKey.currentState!.validate()) {
                        setState(() => _isRegistering = true);
                        final userProvider = Provider.of<UserProvider>(context, listen: false);
                        final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);

                        final departmentToSave = isTeacher
                            ? (_teacherSpecialtyController.text.trim().isNotEmpty
                                ? _teacherSpecialtyController.text.trim()
                                : 'Öğretmen / Eğitim Koçu')
                            : (_isCustomDepartment
                                ? _customDepartmentController.text.trim()
                                : _selectedDepartment);

                        final regEmail = _regEmailController.text.trim();
                        if (!EmailValidator.isValid(regEmail)) {
                          setState(() => _isRegistering = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Lütfen geçerli ve gerçek bir e-posta adresi girin (örn: ogrenci@gmail.com).'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                          return;
                        }

                        final fullName = _regFullNameController.text.trim();
                        final nameParts = fullName.split(RegExp(r'\s+'));
                        final firstName = nameParts.isNotEmpty ? nameParts.first : fullName;
                        final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

                        final registerError = await userProvider.registerUser(
                          firstName: firstName,
                          lastName: lastName,
                          email: regEmail,
                          birthDate: _birthDate,
                          targetExam: isTeacher ? 'Öğretmen / Koç' : _selectedExam,
                          dailyTargetHours: isTeacher ? 0 : _dailyTargetHours,
                          targetDepartment: departmentToSave,
                          targetScore: isTeacher ? 0.0 : _targetScore,
                          targetNet: isTeacher ? 0.0 : _targetNet,
                          password: _regPasswordController.text.trim(),
                          role: _selectedRole,
                          teacherCodeInput: isTeacher ? null : _regTeacherCodeController.text.trim(),
                          schoolName: isTeacher ? null : _regSchoolController.text.trim(),
                          gradeLevel: isTeacher ? null : _selectedGradeLevel,
                          city: _selectedCity,
                        );

                        if (!mounted) return;
                        setState(() => _isRegistering = false);

                        if (registerError != null) {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B), size: 28),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Hesap Zaten Mevcut',
                                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              content: Text(
                                registerError,
                                style: const TextStyle(fontSize: 14, height: 1.4),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Kapat'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    setState(() {
                                      _tabIndex = 0;
                                      _loginEmailController.text = regEmail;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4F46E5),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text('Giriş Yap Sekmesine Git'),
                                ),
                              ],
                            ),
                          );
                          return;
                        }

                        if (!isTeacher) {
                          await settingsProvider.setTargetMinutes(_dailyTargetHours * 60);
                        }

                        if (mounted) {
                          final studyProvider = context.read<StudyProvider>();
                          studyProvider.setCurrentExam(isTeacher ? 'Öğretmen / Koç' : _selectedExam);
                          await studyProvider.clearSchedule();
                        }

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isTeacher
                                    ? '👨‍🏫 Hoş geldin $firstName Hocam! 2 aylık hediye Öğretmen hesabın hazır!'
                                    : '🎉 Hoş geldin $firstName! 2 aylık hediye deneme hesabın hazır!',
                              ),
                              backgroundColor: const Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: isTeacher ? const Color(0xFF0EA5E9) : const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ),
              child: _isRegistering
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text(
                      isTeacher ? 'Öğretmen Hesabı Oluştur 🚀' : 'Öğrenci Hesabı Oluştur 🚀',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildSocialDivider() {
    return const Row(
      children: [
        Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text('veya sosyal hesapla', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
        ),
        Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildSocialButtons(BuildContext context, bool isDark) {
    return Column(
      children: [
        // APPLE İLE GİRİŞ YAP BUTONU
        if (SocialAuthService.appleSignInSupported) ...[
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              SocialAuthHelper.startSocialLogin(context, isGoogle: false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? Colors.white : Colors.black,
              foregroundColor: isDark ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.apple_rounded, size: 24),
                SizedBox(width: 10),
                Text('Apple ile Giriş Yap', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ],

        // GOOGLE İLE GİRİŞ YAP BUTONU
        if (SocialAuthService.googleSignInSupported)
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: () {
              SocialAuthHelper.startSocialLogin(context, isGoogle: true);
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Color(0xFFEA4335), shape: BoxShape.circle),
                  child: const Text('G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
                const SizedBox(width: 10),
                Text(
                  'Google ile Giriş Yap',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
