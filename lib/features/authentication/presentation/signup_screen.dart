import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/authentication_notifier.dart';
import '../data/model/user.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();

  DateTime? birthday;

  /// Dropdown values
  String? gender;
  String? ethnicity;
  String? relationshipStatus;
  PersonalityType? personalityType;
  String? highestEducation;

  /// Options
  final List<String> genderOptions = ['Male', 'Female', 'Other'];
  final List<String> ethnicityOptions = [
    'Asian',
    'Black',
    'Caucasian',
    'Hispanic',
    'Other',
  ];
  final List<String> relationshipOptions = [
    'Single',
    'In a Relationship',
    'Married',
    'Divorced',
  ];
  final List<String> educationOptions = [
    'High School',
    'Bachelor\'s',
    'Master\'s',
    'PhD',
    'Other',
  ];

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    usernameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );
    if (date != null) setState(() => birthday = date);
  }

  void _signUp() {
    if (!_formKey.currentState!.validate() || birthday == null) return;

    ref
        .read(authProvider.notifier)
        .signUp(
          email: emailCtrl.text.trim(),
          password: passwordCtrl.text.trim(),
          username: usernameCtrl.text.trim(),
          ethnicity: ethnicity ?? '',
          gender: gender ?? '',
          relationshipStatus: relationshipStatus ?? '',
          birthday: birthday!,
          personalityType: personalityType?.value ?? '',
          highestEducation: highestEducation ?? '',
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    /// Listen for success / error
    ref.listen(authProvider, (prev, next) {
      next.whenOrNull(
        data: (user) {
          if (user != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Account created. Verify your email.'),
              ),
            );
            Navigator.pop(context); // back to Sign In
          }
        },
        error: (e, _) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        },
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(emailCtrl, 'Email'),
              _field(passwordCtrl, 'Password', isPassword: true),
              _field(usernameCtrl, 'Username'),

              const SizedBox(height: 12),

              /// Gender
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: gender,
                decoration: _dropdownDecoration('Gender'),
                items: genderOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => gender = v),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Select gender' : null,
              ),
              const SizedBox(height: 12),

              /// Ethnicity
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: ethnicity,
                decoration: _dropdownDecoration('Ethnicity'),
                items: ethnicityOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => ethnicity = v),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Select ethnicity' : null,
              ),
              const SizedBox(height: 12),

              /// Relationship Status
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: relationshipStatus,
                decoration: _dropdownDecoration('Relationship Status'),
                items: relationshipOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => relationshipStatus = v),
                validator: (v) => v == null || v.isEmpty
                    ? 'Select relationship status'
                    : null,
              ),
              const SizedBox(height: 12),

              /// Personality Type
              DropdownButtonFormField<PersonalityType>(
                // ignore: deprecated_member_use
                value: personalityType,
                decoration: _dropdownDecoration('Personality Type'),
                items: PersonalityType.values
                    .map(
                      (p) => DropdownMenuItem(value: p, child: Text(p.value)),
                    )
                    .toList(),
                onChanged: (p) => setState(() => personalityType = p),
                validator: (v) => v == null ? 'Select personality type' : null,
              ),
              const SizedBox(height: 12),

              /// Highest Education
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: highestEducation,
                decoration: _dropdownDecoration('Highest Education'),
                items: educationOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => highestEducation = v),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Select highest education' : null,
              ),
              const SizedBox(height: 12),

              /// Birthday picker
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
                title: Text(
                  birthday == null
                      ? 'Select Birthday'
                      : birthday!.toLocal().toString().split(' ')[0],
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickBirthday,
              ),
              const SizedBox(height: 24),

              /// Sign Up button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: authState.isLoading ? null : _signUp,
                  child: authState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Sign Up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
