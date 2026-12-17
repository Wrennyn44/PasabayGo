import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase_service.dart';

class GoogleSignInAccountData {
  const GoogleSignInAccountData({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
}

/// Thin wrapper around [SupabaseClient.auth] for Email/Password registration
/// and Google OAuth Sign-In.
class SupabaseAuthHelper {
  SupabaseAuthHelper._();

  static bool get isSupabaseReady =>
      SupabaseService.useSupabase && SupabaseService.isInitialized;

  /// Optional test hook used in automated widget tests without live Google OAuth.
  static Future<GoogleSignInAccountData> Function()? testGoogleSignInOverride;

  /// Registers the user in Supabase Auth when Supabase is initialized.
  static Future<void> registerEmailAccount({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!isSupabaseReady) return;
    try {
      await SupabaseService.client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': displayName.trim()},
      );
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('already registered')) {
        // Keep local/mock flow consistent if already registered in Supabase
        return;
      }
      rethrow;
    } catch (_) {
      // Ignore on unsupported desktop/test environments
    }
  }

  /// Signs in with Google through Supabase Auth OAuth.
  static Future<GoogleSignInAccountData> signInWithGoogle() async {
    if (testGoogleSignInOverride != null) {
      return testGoogleSignInOverride!();
    }

    if (!isSupabaseReady) {
      throw Exception(
        'Supabase is not initialized. Please restart the app to use Google Sign-In.',
      );
    }

    await SupabaseService.client.auth.signInWithOAuth(OAuthProvider.google);

    final user = SupabaseService.client.auth.currentUser;
    if (user == null || user.email == null || user.email!.isEmpty) {
      throw Exception(
        'Google sign-in did not complete or did not return an email address.',
      );
    }

    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final fullName = (metadata['full_name'] ?? metadata['name'])?.toString();
    final avatarUrl = metadata['avatar_url']?.toString();

    return GoogleSignInAccountData(
      uid: user.id,
      email: user.email!,
      displayName: (fullName != null && fullName.isNotEmpty)
          ? fullName
          : user.email!.split('@').first,
      photoUrl: avatarUrl,
    );
  }
}
