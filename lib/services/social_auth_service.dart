import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'firebase_service.dart';

/// Firebase tarafından doğrulanmış sosyal hesap bilgisi.
/// [email] Google/Apple'ın kendisi tarafından onaylanmış adrestir;
/// kullanıcı tarafından elle yazılmaz.
class SocialAuthAccount {
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? id;
  final bool isGoogle;

  /// Firebase Authentication kullanıcı kimliği (uid)
  final String? firebaseUid;

  /// Firebase ID token (Firestore isteklerinde kimlik doğrulama için)
  final String? firebaseIdToken;

  /// Firebase refresh token
  final String? firebaseRefreshToken;

  const SocialAuthAccount({
    required this.email,
    this.displayName,
    this.photoUrl,
    this.id,
    required this.isGoogle,
    this.firebaseUid,
    this.firebaseIdToken,
    this.firebaseRefreshToken,
  });
}

/// Sosyal giriş sırasında kullanıcıya gösterilecek anlaşılır hata
class SocialAuthException implements Exception {
  final String message;
  const SocialAuthException(this.message);

  @override
  String toString() => message;
}

/// Google ve Apple ile giriş servisi.
///
/// Akış: Telefondaki Google hesabı seçilir -> Google'dan ID token alınır ->
/// token Firebase Authentication'a gönderilip doğrulanır -> doğrulanmış e-posta döner.
class SocialAuthService {
  /// Firebase Console > Authentication > Google > Web SDK configuration
  /// bölümündeki "Web client ID". Android'de ID token alabilmek için gerekli.
  static const String googleWebClientId =
      '104704232110-ld0prcc3bn4t8tgisqvta2boamok4ajf.apps.googleusercontent.com';

  /// Apple ile giriş şimdilik kapalı (App Store onayı ve Apple Developer
  /// ayarları tamamlanınca true yapılacak).
  static const bool appleSignInEnabled = false;

  /// Google ile giriş şu an yalnızca Android uygulamasında destekleniyor.
  /// iOS için Firebase'e iOS uygulaması eklenip GoogleService-Info.plist
  /// yenilenmeli; web için ayrı bir akış gerekiyor.
  static bool get googleSignInSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(serverClientId: googleWebClientId);
    _initialized = true;
  }

  /// Telefondaki Google hesabıyla giriş yapar ve Firebase ile doğrular.
  /// Kullanıcı iptal ederse null döner.
  static Future<SocialAuthAccount?> signInWithGoogle() async {
    if (!googleSignInSupported) {
      throw const SocialAuthException('Google ile giriş bu cihazda henüz desteklenmiyor.');
    }

    try {
      await _ensureInitialized();

      // Her seferinde hesap seçtirmek için önceki oturumu temizle
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}

      final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );

      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthException('Google kimlik bilgisi alınamadı. Lütfen tekrar deneyin.');
      }

      final result = await AppFirebaseService().signInWithIdpToken(
        providerId: 'google.com',
        idToken: idToken,
      );

      if (result == null || result.email.isEmpty) {
        throw const SocialAuthException(
          'Google hesabı doğrulanamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
        );
      }

      return SocialAuthAccount(
        email: result.email.trim().toLowerCase(),
        displayName: result.displayName ?? account.displayName,
        photoUrl: account.photoUrl,
        id: account.id,
        isGoogle: true,
        firebaseUid: result.localId,
        firebaseIdToken: result.idToken,
        firebaseRefreshToken: result.refreshToken,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        debugPrint('Kullanıcı Google girişini iptal etti.');
        return null;
      }
      debugPrint('GoogleSignInException: ${e.code} - ${e.description}');
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          e.code == GoogleSignInExceptionCode.providerConfigurationError) {
        throw const SocialAuthException(
          'Google girişi yapılandırma hatası. Lütfen daha sonra tekrar deneyin.',
        );
      }
      throw const SocialAuthException('Google ile giriş yapılamadı. Lütfen tekrar deneyin.');
    }
  }

  /// Apple Kimliği ile giriş. [appleSignInEnabled] false iken kullanılmaz.
  ///
  /// NOT: Etkinleştirmeden önce Apple'dan gelen identityToken da Firebase'e
  /// (providerId: 'apple.com') gönderilerek doğrulanmalı. Apple e-postayı
  /// yalnızca ilk girişte verir; sonraki girişlerde e-posta Firebase
  /// kaydından okunmalıdır, uydurulmamalıdır.
  static Future<SocialAuthAccount?> signInWithApple() async {
    if (!appleSignInEnabled) {
      throw const SocialAuthException('Apple ile giriş yakında aktif olacak.');
    }

    try {
      final isAvailable = await SignInWithApple.isAvailable();
      if (!isAvailable) {
        throw const SocialAuthException('Apple ile giriş bu cihazda desteklenmiyor.');
      }

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final identityToken = credential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        throw const SocialAuthException('Apple kimlik bilgisi alınamadı.');
      }

      final result = await AppFirebaseService().signInWithIdpToken(
        providerId: 'apple.com',
        idToken: identityToken,
      );
      if (result == null || result.email.isEmpty) {
        throw const SocialAuthException('Apple hesabı doğrulanamadı. Lütfen tekrar deneyin.');
      }

      String? displayName;
      if (credential.givenName != null || credential.familyName != null) {
        displayName = '${credential.givenName ?? ""} ${credential.familyName ?? ""}'.trim();
      }

      return SocialAuthAccount(
        email: result.email.trim().toLowerCase(),
        displayName: displayName ?? result.displayName,
        id: credential.userIdentifier,
        isGoogle: false,
        firebaseUid: result.localId,
        firebaseIdToken: result.idToken,
        firebaseRefreshToken: result.refreshToken,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        debugPrint('Kullanıcı Apple girişini iptal etti.');
        return null;
      }
      debugPrint('SignInWithAppleAuthorizationException: ${e.code} - ${e.message}');
      throw const SocialAuthException('Apple ile giriş yapılamadı. Lütfen tekrar deneyin.');
    }
  }
}
