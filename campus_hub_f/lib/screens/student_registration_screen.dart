
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({super.key});

  @override
  State<StudentRegistrationScreen> createState() =>
      _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState
    extends State<StudentRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  static const String registerApiUrl =
      'http://localhost/campushub_api/register.php';

  final TextEditingController nameController = TextEditingController();
  final TextEditingController enrollmentController =
  TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

  String? selectedUniversity;
  String? selectedCourse;
  String? selectedSemester;

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool agreed = false;
  bool isRegistering = false;

  final List<String> universities = [
    'LJ University',
    'Gujarat University',
    'Nirma University',
    'Ahmedabad University',
  ];

  final List<String> courses = [
    'BCA',
    'B.Sc IT',
    'B.Tech Computer Science',
    'BBA',
    'MCA',
  ];

  final List<String> semesters = [
    'Semester 1',
    'Semester 2',
    'Semester 3',
    'Semester 4',
    'Semester 5',
    'Semester 6',
    'Semester 7',
    'Semester 8',
  ];

  @override
  void dispose() {
    nameController.dispose();
    enrollmentController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  bool get isStrongPassword {
    final password = passwordController.text;

    return password.length >= 8 &&
        password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[a-z]')) &&
        password.contains(RegExp(r'[0-9]')) &&
        password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> registerStudent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedUniversity == null ||
        selectedCourse == null ||
        selectedSemester == null) {
      _showMessage('Please select your university, course, and semester.');
      return;
    }

    if (!agreed) {
      _showMessage(
        'Please agree to the Academic Integrity Policy and Terms of Service.',
      );
      return;
    }

    if (isRegistering) return;

    setState(() {
      isRegistering = true;
    });

    try {
      final response = await http
          .post(
        Uri.parse(registerApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'full_name': nameController.text.trim(),
          'user_id': enrollmentController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text,
          'university': selectedUniversity!,
          'course': selectedCourse!,
          'semester': selectedSemester!,
          // The PHP API must create student accounts only.
          'role': 'student',
        }),
      )
          .timeout(const Duration(seconds: 15));

      Map<String, dynamic> result;

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Unexpected server response');
        }
        result = decoded;
      } on FormatException {
        _showMessage(
          'The server returned an invalid response. Check register.php.',
        );
        return;
      }

      if (!mounted) return;

      if (response.statusCode == 201 && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Account created successfully! Please log in.',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Return to the existing login screen.
        Navigator.pop(context);
      } else {
        _showMessage(
          result['message']?.toString() ??
              'Registration failed. Please try again.',
        );
      }
    } catch (e) {
      if (mounted) {
        _showMessage(
          'Could not connect to CampusHub server. '
              'Check that Apache and MySQL are running in XAMPP.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isRegistering = false;
        });
      }
    }
  }

  InputDecoration _decoration({
    required String hint,
    IconData? icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFC5C5D3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFC5C5D3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFF00236F),
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFBA1A1A)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFBA1A1A),
          width: 2,
        ),
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF131B2E),
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Color(0xFFBA1A1A)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    bool required = true,
    String? Function(String?)? validator,
    bool obscureText = false,
    Widget? suffixIcon,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          decoration: _decoration(
            hint: hint,
            icon: icon,
            suffixIcon: suffixIcon,
          ),
          validator: validator,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _dropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: true),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: _decoration(hint: hint),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Color(0xFF00236F),
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final password = passwordController.text;
    int strength = 0;

    if (password.length >= 8) strength++;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: isRegistering
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Color(0xFF00236F),
                          ),
                          label: const Text(
                            'Back to Login',
                            style: TextStyle(
                              color: Color(0xFF00236F),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E7FF),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            'Campus Verification',
                            style: TextStyle(
                              color: Color(0xFF00236F),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      const Text(
                        'Create Student Account',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF131B2E),
                        ),
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Register with your university credentials to '
                            'access lecture notes, exam resources, and campus communities.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: Color(0xFF444651),
                        ),
                      ),
                      const SizedBox(height: 30),

                      _field(
                        label: 'Full Name',
                        hint: 'Enter your full name',
                        controller: nameController,
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      _field(
                        label: 'Enrollment Number',
                        hint: 'e.g. LJ2024CS0842',
                        controller: enrollmentController,
                        icon: Icons.badge_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your enrollment number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      _field(
                        label: 'University Email Address',
                        hint: 'e.g. student@university.edu',
                        controller: emailController,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your university email';
                          }
                          if (!RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(value.trim())) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      _field(
                        label: 'Mobile Number',
                        hint: 'Enter your mobile number',
                        controller: mobileController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your mobile number';
                          }
                          if (!RegExp(r'^[0-9]{10,15}$')
                              .hasMatch(value.trim())) {
                            return 'Enter a valid number (10–15 digits)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      _dropdown(
                        label: 'Select University',
                        hint: 'Choose your university',
                        value: selectedUniversity,
                        items: universities,
                        onChanged: (value) {
                          setState(() => selectedUniversity = value);
                        },
                      ),
                      const SizedBox(height: 20),

                      _dropdown(
                        label: 'Course / Degree',
                        hint: 'Select your course',
                        value: selectedCourse,
                        items: courses,
                        onChanged: (value) {
                          setState(() => selectedCourse = value);
                        },
                      ),
                      const SizedBox(height: 20),

                      _dropdown(
                        label: 'Semester',
                        hint: 'Select semester',
                        value: selectedSemester,
                        items: semesters,
                        onChanged: (value) {
                          setState(() => selectedSemester = value);
                        },
                      ),
                      const SizedBox(height: 20),

                      _field(
                        label: 'Create Password',
                        hint: 'Create a strong password',
                        controller: passwordController,
                        icon: Icons.lock_outline,
                        obscureText: hidePassword,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please create a password';
                          }
                          if (value.length < 8) {
                            return 'Password must contain at least 8 characters';
                          }
                          if (!RegExp(r'[A-Z]').hasMatch(value) ||
                              !RegExp(r'[a-z]').hasMatch(value) ||
                              !RegExp(r'[0-9]').hasMatch(value) ||
                              !RegExp(r'[!@#$%^&*(),.?":{}|<>]')
                                  .hasMatch(value)) {
                            return 'Use uppercase, lowercase, a number and a symbol';
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: List.generate(4, (index) {
                          return Expanded(
                            child: Container(
                              height: 5,
                              margin: EdgeInsets.only(
                                right: index == 3 ? 0 : 5,
                              ),
                              decoration: BoxDecoration(
                                color: index < strength
                                    ? const Color(0xFF006398)
                                    : const Color(0xFFE2E7FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isStrongPassword
                                ? 'Strong Security Level'
                                : 'Password Strength',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isStrongPassword
                                  ? const Color(0xFF006398)
                                  : const Color(0xFF444651),
                            ),
                          ),
                          if (isStrongPassword)
                            const Text(
                              'Strong password',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF006398),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      _field(
                        label: 'Confirm Password',
                        hint: 'Confirm your password',
                        controller: confirmPasswordController,
                        icon: Icons.lock_outline,
                        obscureText: hideConfirmPassword,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              hideConfirmPassword = !hideConfirmPassword;
                            });
                          },
                          icon: Icon(
                            hideConfirmPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: agreed,
                            activeColor: const Color(0xFF00236F),
                            onChanged: (value) {
                              setState(() => agreed = value ?? false);
                            },
                          ),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Text(
                                'I agree to the University Academic Integrity '
                                    'Policy & Terms of Service.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: Color(0xFF444651),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        height: 54,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                          isRegistering ? null : registerStudent,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00236F),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                            const Color(0xFF7F8CA8),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isRegistering
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Text(
                            'Create Student Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already registered? ',
                            style: TextStyle(
                              color: Color(0xFF444651),
                            ),
                          ),
                          GestureDetector(
                            onTap: isRegistering
                                ? null
                                : () => Navigator.pop(context),
                            child: const Text(
                              'Log in here',
                              style: TextStyle(
                                color: Color(0xFF00236F),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
