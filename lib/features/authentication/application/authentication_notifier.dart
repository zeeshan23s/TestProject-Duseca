import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/model/user.dart';
import '../data/authentication_repository.dart';

final supabaseAuthRepositoryProvider = Provider<SupabaseAuthRepository>((ref) {
  return SupabaseAuthRepository();
});

final authProvider = AsyncNotifierProvider<AuthNotifier, AppUser?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AppUser?> {
  late final SupabaseAuthRepository _repo;

  @override
  Future<AppUser?> build() async {
    _repo = ref.read(supabaseAuthRepositoryProvider);

    /// Restore session if exists
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    return _repo.signInWithEmail(email: user.email!, password: '');
  }

  /// 🔹 Sign Up
  Future<AppUser?> signUp({
    required String email,
    required String password,
    required String username,
    required String ethnicity,
    required String gender,
    required String relationshipStatus,
    required DateTime birthday,
    required String personalityType,
    required String highestEducation,
  }) async {
    state = const AsyncValue.loading();

    try {
      final appUser = await _repo.signUpWithEmail(
        email: email,
        password: password,
        username: username,
        ethnicity: ethnicity,
        gender: gender,
        relationshipStatus: relationshipStatus,
        birthday: birthday,
        personalityType: personalityType,
        highestEducation: highestEducation,
      );

      state = AsyncValue.data(appUser);
      return appUser;
    } on AuthException catch (e, st) {
      // Supabase auth-specific error
      state = AsyncValue.error(e.message, st);
      return null;
    } on PostgrestException catch (e, st) {
      // Supabase database error
      state = AsyncValue.error(e.message, st);
      return null;
    } catch (e, st) {
      // Generic error
      state = AsyncValue.error(e.toString(), st);
      return null;
    }
  }

  /// 🔹 Sign In
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();

    try {
      final appUser = await _repo.signInWithEmail(
        email: email,
        password: password,
      );

      final verified = await _repo.isEmailVerified();
      if (!verified) {
        state = AsyncValue.error(
          'Email not verified. Please check your inbox.',
          StackTrace.current,
        );
        return null;
      }

      state = AsyncValue.data(appUser);
      return appUser;
    } on AuthException catch (e, st) {
      state = AsyncValue.error(e.message, st);
      return null;
    } on PostgrestException catch (e, st) {
      state = AsyncValue.error(e.message, st);
      return null;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return null;
    }
  }

  /// 🔹 Resend Verification Email
  Future<void> resendVerificationEmail(String email) async {
    try {
      await _repo.resendVerificationEmail(email);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// 🔹 Verify Email Token (from deep link)
  Future<void> verifyEmailToken(String token) async {
    state = const AsyncValue.loading();

    try {
      // Supabase email verification
      await _repo.supabase.auth.verifyOTP(type: OtpType.email, token: token);

      // Refresh current user
      final user = _repo.supabase.auth.currentUser;

      if (user == null) {
        state = const AsyncValue.data(null);
        return;
      }

      // Fetch user profile
      final profile = await _repo.supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      state = AsyncValue.data(AppUser.fromMap(profile));
    } on AuthException catch (e, st) {
      state = AsyncValue.error('Email verification failed: ${e.message}', st);
    } on PostgrestException catch (e, st) {
      state = AsyncValue.error('Database error: ${e.message}', st);
    } catch (e, st) {
      state = AsyncValue.error('Unexpected error: $e', st);
    }
  }

  /// 🔹 Sign Out
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _repo.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
