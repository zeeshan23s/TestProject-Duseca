import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dream_catcher/features/authentication/data/authentication_repository.dart';
import 'package:dream_catcher/features/authentication/data/model/user.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() {
  final authRepo = SupabaseAuthRepository();

  setUpAll(() async {
    // Load env variables
    await dotenv.load(fileName: ".env");

    // Initialize Supabase
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL'] ?? '',
      anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    );
  });

  group('SupabaseAuthRepository Tests', () {
    const testEmail = 'rztesting23s@gmail.com';
    const testPassword = 'TestPassword123!';
    const testUsername = 'testuser';
    const testEthnicity = 'TestEthnicity';
    const testGender = 'Other';
    const testRelationshipStatus = 'Single';
    final testBirthday = DateTime(1990, 1, 1);
    const testPersonalityType = 'I/E';
    const testHighestEducation = 'Bachelor';

    test('Sign Up with Email', () async {
      final user = await authRepo.signUpWithEmail(
        email: testEmail,
        password: testPassword,
        username: testUsername,
        ethnicity: testEthnicity,
        gender: testGender,
        relationshipStatus: testRelationshipStatus,
        birthday: testBirthday,
        personalityType: testPersonalityType,
        highestEducation: testHighestEducation,
      );

      expect(user, isA<AppUser>());
      expect(user!.email, testEmail);
      expect(user.username, testUsername);
    });

    test('Sign In with Email', () async {
      final user = await authRepo.signInWithEmail(
        email: testEmail,
        password: testPassword,
      );

      expect(user, isA<AppUser>());
      expect(user!.email, testEmail);
      expect(user.username, testUsername);
    });

    test('Check Email Verification Status', () async {
      final isVerified = await authRepo.isEmailVerified();
      expect(isVerified, isA<bool>());
    });

    test('Resend Verification Email', () async {
      await authRepo.resendVerificationEmail(testEmail);
    });

    test('Sign Out', () async {
      await authRepo.signOut();
      final currentUser = Supabase.instance.client.auth.currentUser;
      expect(currentUser, isNull);
    });
  });
}
