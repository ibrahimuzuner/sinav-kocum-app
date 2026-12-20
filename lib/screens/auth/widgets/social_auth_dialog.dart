import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/user_profile_model.dart';
import '../../../providers/study_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../services/social_auth_service.dart';

class SocialAuthHelper {
  /// Google veya Apple ile giriş / kayıt sürecini başlatır.
  ///
  /// E-posta adresi her zaman Google/Apple tarafından doğrulanmış olarak gelir.
  /// Doğrulama başarısız olursa kullanıcıdan elle e-posta İSTENMEZ; hata gösterilir.
  static Future<void> startSocialLogin(BuildContext context, {required bool isGoogle}) async {
    _showLoading(context, isGoogle: isGoogle);

    SocialAuthAccount? account;
    String? errorMessage;

    try {
      account = isGoogle
          ? await SocialAuthService.signInWithGoogle()
          : await SocialAuthService.signInWithApple();
    } on SocialAuthException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      debugPrint('Sosyal giriş hatası: $e');
      errorMessage = '${isGoogle ? "Google" : "Apple"} ile giriş yapılamadı. Lütfen tekrar deneyin.';
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    if (!context.mounted) return;

    if (errorMessage != null) {
      _showError(context, errorMessage);
      return;
    }

    // Kullanıcı iptal etti
    if (account == null) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final studyProvider = Provider.of<StudyProvider>(context, listen: false);

    // 1. Kayıtlı kullanıcı -> doğrudan giriş
    final exists = await userProvider.loginWithSocialEmail(account.email);
    if (!context.mounted) return;

    if (exists && userProvider.userProfile != null) {
      final existing = userProvider.userProfile!;
      studyProvider.setCurrentExam(existing.targetExam);
      await studyProvider.syncAllFromCloud(profile: existing);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Hoş geldin, ${existing.firstName}! ${isGoogle ? "Google" : "Apple"} hesabınla giriş yaptın 👋',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
      return;
    }

    // 2. Yeni kullanıcı -> rol ve hedef sınav seçtir, sonra kaydet
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SocialRegisterModal(account: account!),
    );
  }

  /// Doğrulanmış sosyal hesapla yeni kullanıcı kaydı oluşturur
  static Future<void> registerNewSocialUser(
    BuildContext context, {
    required SocialAuthAccount account,
    String role = 'student',
    String? targetExam,
    String? teacherBranch,
  }) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final studyProvider = Provider.of<StudyProvider>(context, listen: false);

    final examToSave = role == 'teacher' ? 'Öğretmen / Koç' : (targetExam ?? ExamTypes.availableExams.first);
    final UserProfileModel newProfile;
    try {
      newProfile = await userProvider.registerSocialUser(
        email: account.email,
        displayName: account.displayName,
        role: role,
        targetExam: examToSave,
        targetDepartment: role == 'teacher'
            ? (teacherBranch != null && teacherBranch.isNotEmpty ? teacherBranch : 'Öğretmen / Eğitim Koçu')
            : null,
      );
    } catch (e) {
      debugPrint('Sosyal kayıt hatası: $e');
      if (context.mounted) {
        _showError(context, 'Kayıt tamamlanamadı. İnternet bağlantını kontrol edip tekrar dene.');
      }
      return;
    }

    studyProvider.setCurrentExam(newProfile.targetExam);
    await studyProvider.clearSchedule();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Hoş geldin, ${newProfile.firstName}! ${account.isGoogle ? "Google" : "Apple"} hesabın bağlandı ve 2 aylık hediye üyeliğin başladı 🎓',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  static void _showLoading(BuildContext context, {required bool isGoogle}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color ?? Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: isGoogle ? const Color(0xFFEA4335) : const Color(0xFF4F46E5),
                  strokeWidth: 3,
                ),
                const SizedBox(height: 18),
                Text(
                  isGoogle ? 'Google hesabı doğrulanıyor...' : 'Apple Kimliği doğrulanıyor...',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Lütfen bekleyin',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

/// Google/Apple ile ilk kez giriş yapan kullanıcıdan yalnızca rol ve hedef
/// sınav seçimini alır. E-posta düzenlenemez; doğrulanmış hesaptan gelir.
class SocialRegisterModal extends StatefulWidget {
  final SocialAuthAccount account;

  const SocialRegisterModal({super.key, required this.account});

  @override
  State<SocialRegisterModal> createState() => _SocialRegisterModalState();
}

class _SocialRegisterModalState extends State<SocialRegisterModal> {
  final TextEditingController _branchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _selectedRole = 'student';
  String _selectedExam = ExamTypes.availableExams.first;
  bool _isLoading = false;

  bool get _isGoogle => widget.account.isGoogle;

  @override
  void dispose() {
    _branchController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await SocialAuthHelper.registerNewSocialUser(
        context,
        account: widget.account,
        role: _selectedRole,
        targetExam: _selectedRole == 'teacher' ? 'Öğretmen / Koç' : _selectedExam,
        teacherBranch: _selectedRole == 'teacher' ? _branchController.text.trim() : null,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('Sosyal kayıt hatası: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kayıt tamamlanamadı. Lütfen tekrar deneyin.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sürükleme Tutamacı
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Başlık & Logo
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _isGoogle
                            ? const Color(0xFFEA4335).withValues(alpha: 0.12)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.12)
                                : const Color(0xFF0F172A).withValues(alpha: 0.08)),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: _isGoogle
                            ? Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEA4335),
                                  shape: BoxShape.circle,
                                ),
                                child: const Text(
                                  'G',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.apple_rounded,
                                size: 28,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hesabını Tamamla',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Sana uygun içerikleri hazırlamamız için birkaç seçim yap',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3 Ay Ücretsiz Deneme Müjdesi
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Text('🎁', style: TextStyle(fontSize: 24)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'İlk 2 Ay Tamamen Hediye!',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tüm PRO özellikler anında açılır, ekstra form doldurmanıza gerek yoktur.',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Rol Seçimi: Öğrenci / Öğretmen
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _selectedRole = 'student'),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedRole == 'student'
                                ? const Color(0xFF4F46E5).withValues(alpha: 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedRole == 'student'
                                  ? const Color(0xFF4F46E5)
                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                              width: _selectedRole == 'student' ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '🎓 Öğrenciyim',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: _selectedRole == 'student'
                                    ? const Color(0xFF4F46E5)
                                    : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _selectedRole = 'teacher'),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedRole == 'teacher'
                                ? const Color(0xFF10B981).withValues(alpha: 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedRole == 'teacher'
                                  ? const Color(0xFF10B981)
                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                              width: _selectedRole == 'teacher' ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '👨‍🏫 Öğretmenim',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: _selectedRole == 'teacher'
                                    ? const Color(0xFF10B981)
                                    : (isDark ? Colors.white70 : Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (_selectedRole == 'teacher') ...[
                  // ÖĞRETMEN İÇİN BRANŞ ALANI (HEDEF SINAV YOK!)
                  const Text(
                    'Branş / Uzmanlık Alanınız',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _branchController,
                    decoration: InputDecoration(
                      hintText: 'Örn: Matematik, Fizik, Türkçe, Rehberlik / PDR',
                      prefixIcon: const Icon(Icons.school_outlined, color: Color(0xFF10B981)),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                    validator: (val) {
                      if (_selectedRole == 'teacher' && (val == null || val.trim().isEmpty)) {
                        return 'Lütfen branşınızı girin';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ] else ...[
                  // ÖĞRENCİ İÇİN HEDEF SINAV SEÇİMİ
                  const Text(
                    'Hedef Sınav',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedExam,
                        isExpanded: true,
                        items: ExamTypes.availableExams.map((exam) {
                          return DropdownMenuItem<String>(
                            value: exam,
                            child: Text(
                              exam,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedExam = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Doğrulanmış hesap (düzenlenemez)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isGoogle ? 'Google hesabın' : 'Apple hesabın',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              ),
                            ),
                            Text(
                              widget.account.email,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isGoogle
                          ? const Color(0xFFEA4335)
                          : (isDark ? const Color(0xFF4F46E5) : Colors.black),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                          )
                        : const Text(
                            'Kaydı Tamamla 🚀',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
