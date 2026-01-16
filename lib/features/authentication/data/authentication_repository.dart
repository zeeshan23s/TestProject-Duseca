import 'package:dream_catcher/features/authentication/data/model/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthRepository {
  SupabaseClient get supabase => Supabase.instance.client;

  /// Email / password sign up
  Future<AppUser?> signUpWithEmail({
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
    // 1️⃣ Sign up with Supabase Auth
    final authRes = await supabase.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: 'dreamcatcher://verify-email',
    );

    if (authRes.user == null) {
      throw Exception('User could not be created.');
    }

    final userId = authRes.user!.id;

    // 2️⃣ Save profile row
    try {
      await supabase.from('users').insert({
        'id': userId,
        'email': email,
        'username': username,
        'ethnicity': ethnicity,
        'gender': gender,
        'relationship_status': relationshipStatus,
        'birthday': birthday.toIso8601String(),
        'personality_type': personalityType,
        'highest_education_level': highestEducation,
      });
    } catch (e) {
      throw Exception('Failed to save profile data: $e');
    }

    // 3️⃣ Fetch the created profile
    final profile = await supabase
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    return AppUser.fromMap(profile);
  }

  /// Email/password login
  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = res.user;

    if (user == null) {
      throw Exception('Invalid email or password.');
    }

    final profile = await supabase
        .from('users')
        .select()
        .eq('id', user.id)
        .single();

    return AppUser.fromMap(profile);
  }

  /// Verify email status
  Future<bool> isEmailVerified() async {
    final user = supabase.auth.currentUser;
    return user?.emailConfirmedAt != null;
  }

  /// Resend verification email
  Future<void> resendVerificationEmail(String email) async {
    await supabase.auth.resend(type: OtpType.email, email: email);
  }

  /// Sign out
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}
