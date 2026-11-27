
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'student_registration_screen.dart';
import 'student_home_dashboard.dart';
import 'professor_home_dashboard.dart';
import 'admin_dashboard_screen.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key});

  @override
  State<AuthenticationScreen> createState() =>
      _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  final TextEditingController loginIdController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  // For Flutter Web running in Edge on this laptop.
  static const String apiUrl =
      'http://localhost/campushub_api/login.php';

  bool obscurePassword = true;
  bool rememberId = false;
  bool isLoading = false;

  // 0 = Student, 1 = Professor, 2 = Admin
  int selectedRole = 0;

  final Color primary = const Color(0xFF00236F);
  final Color secondary = const Color(0xFF006398);
  final Color background = const Color(0xFFFAF8FF);
  final Color surfaceLow = const Color(0xFFF2F3FF);
  final Color surfaceHigh = const Color(0xFFE2E7FF);
  final Color textColor = const Color(0xFF131B2E);
  final Color secondaryText = const Color(0xFF444651);
  final Color outline = const Color(0xFF757682);

  @override
  void initState() {
    super.initState();
    loadRememberedId();
  }

  Future<void> loadRememberedId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;

      final savedId = prefs.getString('remembered_login_id');

      if (savedId != null && savedId.isNotEmpty) {
        setState(() {
          loginIdController.text = savedId;
          rememberId = true;
        });
      }
    } catch (_) {
      // Login remains usable if preferences cannot be loaded.
    }
  }

  String get roleName {
    if (selectedRole == 1) return 'Professor';
    if (selectedRole == 2) return 'Admin';
    return 'Student';
  }

  String get apiRole {
    if (selectedRole == 1) return 'professor';
    if (selectedRole == 2) return 'admin';
    return 'student';
  }

  String get loginLabel {
    if (selectedRole == 1) return 'Faculty ID / Academic User ID';
    if (selectedRole == 2) return 'Admin ID';
    return 'Enrollment Number / Academic User ID';
  }

  String get loginHint {
    if (selectedRole == 1) return 'e.g. FAC2024012';
    if (selectedRole == 2) return 'e.g. ADMIN001';
    return 'e.g. LJ2024CS0842';
  }

  String get informationText {
    if (selectedRole == 1) {
      return 'Professors: Use your university-issued Faculty ID to access teaching resources, student communication, schedules, and academic management.';
    }

    if (selectedRole == 2) {
      return 'Administrators: Use your authorized Admin ID to access university management, users, communities, and academic administration.';
    }

    return 'Students: Use your university-issued enrollment ID (e.g., LJ2024CS0842) to access class schedules, grading, and submissions.';
  }

  String get ssoText {
    if (selectedRole == 1) {
      return 'LJ University Faculty Portal SSO';
    }

    if (selectedRole == 2) {
      return 'LJ University Admin Portal SSO';
    }

    return 'LJ University Student Portal SSO';
  }

  // LOGIN API AND ROLE-BASED DASHBOARD NAVIGATION

  Future<void> signIn() async {
    if (isLoading) return;

    final loginId = loginIdController.text.trim();
    final password = passwordController.text;

    if (loginId.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter your $loginLabel and Password.',
          ),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http
          .post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          // login.php accepts identifier or email.
          // Keep the field name in sync with your PHP API.
          'identifier': loginId,
          'password': password,
          'role': apiRole,
        }),
      )
          .timeout(const Duration(seconds: 20));

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'The server returned an unexpected response.',
        );
      }

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        final token = decoded['token'];
        final user = decoded['user'];

        if (token is! String ||
            token.isEmpty ||
            user is! Map<String, dynamic>) {
          throw const FormatException(
            'The server response is missing login information.',
          );
        }

        // Ensure the account role matches the selected login role.
        final returnedRole =
        user['role']?.toString().toLowerCase();

        if (returnedRole != apiRole) {
          throw const FormatException(
            'The account role does not match the selected login role.',
          );
        }

        final prefs = await SharedPreferences.getInstance();

        // Save the token for authenticated API requests.
        await prefs.setString('auth_token', token);
        await prefs.setString('user_data', jsonEncode(user));

        if (rememberId) {
          await prefs.setString(
            'remembered_login_id',
            loginId,
          );
        } else {
          await prefs.remove('remembered_login_id');
        }

        if (!mounted) return;

        setState(() {
          isLoading = false;
        });

        // Navigate to the correct dashboard.
        if (returnedRole == 'student') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const StudentHomeDashboard(),
            ),
          );
        } else if (returnedRole == 'professor') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const ProfessorHomeDashboard(),
            ),
          );
        } else if (returnedRole == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
              const AdminDashboardScreen(),
            ),
          );
        }
      } else {
        final message = decoded['message'] is String
            ? decoded['message'] as String
            : 'Login failed. Please try again.';

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } on http.ClientException {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not reach the API. Check XAMPP and the server address.',
          ),
        ),
      );
    } on FormatException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message.isNotEmpty
                ? e.message
                : 'The server returned an invalid response.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final message = e.toString().contains('TimeoutException')
          ? 'The login request timed out. Check XAMPP and try again.'
          : 'Could not connect to CampusHub. Check XAMPP and try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    loginIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/campus_hub_logo.png',
                        width: 72,
                        height: 72,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: surfaceHigh,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 17,
                              color: primary,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Official University Gateway',
                              style: TextStyle(
                                color: primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Center(
                      child: Text(
                        'Welcome Back',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Center(
                      child: Text(
                        'Sign in to access your university academic dashboard',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ROLE SELECTOR
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: surfaceLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFC5C5D3),
                        ),
                      ),
                      child: Row(
                        children: [
                          _roleButton(
                            title: 'Student',
                            icon: Icons.school_outlined,
                            index: 0,
                          ),
                          _roleButton(
                            title: 'Professor',
                            icon: Icons.person_outline_rounded,
                            index: 1,
                          ),
                          _roleButton(
                            title: 'Admin',
                            icon: Icons.admin_panel_settings_outlined,
                            index: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // INFORMATION CARD
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        key: ValueKey(selectedRole),
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFC9E4FA),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: secondary,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                informationText,
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _fieldLabel(loginLabel, required: true),
                    const SizedBox(height: 8),

                    TextField(
                      controller: loginIdController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: loginHint,
                        hintStyle: TextStyle(
                          color: outline,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          selectedRole == 0
                              ? Icons.badge_outlined
                              : selectedRole == 1
                              ? Icons.person_outline_rounded
                              : Icons.admin_panel_settings_outlined,
                          color: primary,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: outline.withValues(alpha: 0.35),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: outline.withValues(alpha: 0.35),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _fieldLabel('Password', required: true),
                    const SizedBox(height: 8),

                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => signIn(),
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(
                          color: outline,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: primary,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: outline,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: outline.withValues(alpha: 0.35),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: outline.withValues(alpha: 0.35),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // REMEMBER + FORGOT PASSWORD
                    Row(
                      children: [
                        Checkbox(
                          value: rememberId,
                          activeColor: primary,
                          onChanged: (value) {
                            setState(() {
                              rememberId = value ?? false;
                            });
                          },
                        ),
                        Flexible(
                          child: Text(
                            'Remember my ID',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Password recovery will be added later.',
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              color: primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // SIGN IN BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                          primary.withValues(alpha: 0.65),
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                            : Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Text(
                              'Sign In as $roleName',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // DIVIDER
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: outline.withValues(alpha: 0.25),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                          ),
                          child: Text(
                            'Or quick authenticate with',
                            style: TextStyle(
                              color: outline,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: outline.withValues(alpha: 0.25),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // SSO BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '$ssoText will be connected later.',
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primary,
                          side: BorderSide(
                            color: primary.withValues(alpha: 0.35),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_outlined,
                              color: primary,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                ssoText,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // SECURITY CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.shield_outlined,
                              color: primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '256-Bit Encrypted Portal',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'LJ Institute Central Authentication Service',
                                  style: TextStyle(
                                    color: secondaryText,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // STUDENT CREATE ACCOUNT
                    if (selectedRole == 0) ...[
                      const SizedBox(height: 26),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 13,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const StudentRegistrationScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Create Account',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // HELP DESK
                    Center(
                      child: Text(
                        'IT Helpdesk: ext 4040 • support@campus.lj.edu',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: outline,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ROLE BUTTON

  Widget _roleButton({
    required String title,
    required IconData icon,
    required int index,
  }) {
    final bool selected = selectedRole == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedRole = index;
            loginIdController.clear();
            passwordController.clear();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ]
                : null,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 21,
                color: selected ? primary : secondaryText,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  color: selected ? primary : secondaryText,
                  fontSize: 12,
                  fontWeight:
                  selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FIELD LABEL

  Widget _fieldLabel(
      String text, {
        bool required = false,
      }) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: textColor,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        children: required
            ? [
          const TextSpan(
            text: ' *',
            style: TextStyle(
              color: Color(0xFFBA1A1A),
            ),
          ),
        ]
            : null,
      ),
    );
  }
}
