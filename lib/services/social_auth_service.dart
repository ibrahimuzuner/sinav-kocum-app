import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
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

  /// Firebase'e kayıtlı iOS uygulamasının Google OAuth istemcisi
  /// (GoogleService-Info.plist içindeki CLIENT_ID).
  static const String googleIosClientId =
      '104704232110-8r5kcg3v35okgs721psqq47p51rpsq1i.apps.googleusercontent.com';

  /// Apple ile giriş yalnızca iPhone/iPad uygulamasında gösterilir.
  /// (Android ve web için Apple'da ayrı "Services ID" kurulumu gerekir.)
  static bool get appleSignInSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Geriye dönük uyumluluk için
  static bool get appleSignInEnabled => appleSignInSupported;

  /// Google ile giriş Android ve iOS uygulamalarında destekleniyor.
  /// Web için ayrı bir akış gerekiyor.
  static bool get googleSignInSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await GoogleSignIn.instance.initialize(
        clientId: googleIosClientId,
        serverClientId: googleWebClientId,
      );
    } else {
      await GoogleSignIn.instance.initialize(serverClientId: googleWebClientId);
    }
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
        throw SocialAuthException(
          'Google hesabı doğrulanamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.\n'
          '(Kod: ${AppFirebaseService().lastIdpError ?? "bilinmiyor"})',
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

  /// Apple'ın tekrar saldırılarına karşı istediği rastgele "nonce" değeri
  static String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  static String _sha256(String input) => sha256.convert(utf8.encode(input)).toString();

  /// Apple Kimliği ile giriş (sadece iPhone/iPad).
  ///
  /// Apple'dan gelen kimlik token'ı Firebase'e (providerId: 'apple.com') gönderilip
  /// doğrulanır. Apple, kullanıcının adını sadece ilk girişte verir; e-posta ise
  /// her seferinde Firebase'in doğruladığı kayıttan okunur (uydurulmaz).
  static Future<SocialAuthAccount?> signInWithApple() async {
    if (!appleSignInSupported) {
      throw const SocialAuthException('Apple ile giriş bu cihazda desteklenmiyor.');
    }

    try {
      final isAvailable = await SignInWithApple.isAvailable();
      if (!isAvailable) {
        throw const SocialAuthException('Apple ile giriş bu cihazda desteklenmiyor.');
      }

      final rawNonce = _generateNonce();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: _sha256(rawNonce),
      );

      final identityToken = credential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        throw const SocialAuthException('Apple kimlik bilgisi alınamadı.');
      }

      final firebase = AppFirebaseService();
      final result = await firebase.signInWithIdpToken(
        providerId: 'apple.com',
        idToken: identityToken,
        rawNonce: rawNonce,
      );
      if (result == null || result.email.isEmpty) {
        throw SocialAuthException(
          'Apple hesabı doğrulanamadı. Lütfen tekrar deneyin.\n(Kod: ${firebase.lastIdpError ?? "bilinmiyor"})',
        );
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
      throw SocialAuthException(
        'Apple ile giriş yapılamadı. Lütfen tekrar deneyin.\n(Kod: ${e.code.name} - ${e.message})',
      );
    } on SocialAuthException {
      rethrow;
    } catch (e) {
      debugPrint('Apple girişi beklenmeyen hata: $e');
      throw SocialAuthException('Apple ile giriş yapılamadı.\n(Kod: $e)');
    }
  }
}
