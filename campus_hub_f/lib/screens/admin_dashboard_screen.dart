
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const String baseUrl = 'http://localhost/campushub_api/';

  bool isLoading = true;
  bool isSaving = false;

  String errorMessage = '';
  String selectedRole = 'All';

  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // Get the authentication token saved during login.
  Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Your session has expired. Please log in again.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Convert the API response into JSON.
  Map<String, dynamic> decodeResponse(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Unexpected response from the server.');
    } on FormatException {
      throw Exception(
        'The server returned an invalid response. '
            'Check that XAMPP and the PHP API are running.',
      );
    }
  }

  // Send a POST request to one of the admin CRUD endpoints.
  Future<Map<String, dynamic>> sendRequest({
    required String file,
    required Map<String, dynamic> body,
  }) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse('$baseUrl$file'),
      headers: headers,
      body: jsonEncode(body),
    );

    final data = decodeResponse(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message']?.toString() ??
            'The request failed (${response.statusCode}).',
      );
    }

    return data;
  }

  // Load all students and professors for this administrator's university.
  Future<void> loadUsers() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }

    try {
      final headers = await getHeaders();

      final response = await http.get(
        Uri.parse('${baseUrl}admin_list_users.php'),
        headers: headers,
      );

      final data = decodeResponse(response);

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          data['success'] != true) {
        throw Exception(
          data['message']?.toString() ??
              'Unable to load accounts.',
        );
      }

      final rawUsers = data['users'];

      if (rawUsers is! List) {
        throw Exception(
          'The API response does not contain a valid users list.',
        );
      }

      final loadedUsers = rawUsers
          .whereType<Map>()
          .map(
            (item) => Map<String, dynamic>.from(item),
      )
          .toList();

      if (!mounted) return;

      setState(() {
        users = loadedUsers;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  List<Map<String, dynamic>> get filteredUsers {
    if (selectedRole == 'All') {
      return users;
    }

    return users.where((user) {
      return user['role']?.toString().toLowerCase() ==
          selectedRole.toLowerCase();
    }).toList();
  }

  int get studentCount {
    return users.where((user) {
      return user['role']?.toString().toLowerCase() == 'student';
    }).length;
  }

  int get professorCount {
    return users.where((user) {
      return user['role']?.toString().toLowerCase() == 'professor';
    }).length;
  }

  String valueOf(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  // Show the Add Account or Edit Account dialog.
  Future<void> showUserDialog({
    Map<String, dynamic>? user,
  }) async {
    final isEditing = user != null;

    final nameController = TextEditingController(
      text: valueOf(user?['full_name']),
    );

    final userIdController = TextEditingController(
      text: valueOf(user?['user_id']),
    );

    final emailController = TextEditingController(
      text: valueOf(user?['email']),
    );

    final courseController = TextEditingController(
      text: valueOf(user?['course']),
    );

    final semesterController = TextEditingController(
      text: valueOf(user?['semester']),
    );

    final passwordController = TextEditingController();

    String role = valueOf(user?['role']).isEmpty
        ? 'student'
        : valueOf(user?['role']).toLowerCase();

    String dialogError = '';
    bool dialogSaving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submitForm() async {
              if (dialogSaving) return;

              final name = nameController.text.trim();
              final userId = userIdController.text.trim();
              final email = emailController.text.trim();
              final course = courseController.text.trim();
              final semester = semesterController.text.trim();
              final password = passwordController.text;

              if (name.isEmpty ||
                  userId.isEmpty ||
                  email.isEmpty) {
                setDialogState(() {
                  dialogError =
                  'Please fill in the name, user ID, and email.';
                });
                return;
              }

              if (!RegExp(
                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
              ).hasMatch(email)) {
                setDialogState(() {
                  dialogError = 'Please enter a valid email address.';
                });
                return;
              }

              if (!isEditing && password.length < 8) {
                setDialogState(() {
                  dialogError =
                  'The initial password must be at least 8 characters.';
                });
                return;
              }

              setDialogState(() {
                dialogSaving = true;
                dialogError = '';
              });

              if (mounted) {
                setState(() {
                  isSaving = true;
                });
              }

              try {
                final body = <String, dynamic>{
                  'full_name': name,
                  'user_id': userId,
                  'email': email,
                  'role': role,
                  'course': course.isEmpty ? null : course,
                  'semester':
                  semester.isEmpty ? null : semester,
                };

                if (isEditing) {
                  body['id'] = user!['id'];
                } else {
                  body['password'] = password;
                }

                await sendRequest(
                  file: isEditing
                      ? 'admin_update_user.php'
                      : 'admin_create_user.php',
                  body: body,
                );

                if (!mounted) return;

                Navigator.of(dialogContext).pop();

                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEditing
                          ? 'Account updated successfully.'
                          : 'Account created successfully.',
                    ),
                  ),
                );

                await loadUsers();
              } catch (e) {
                setDialogState(() {
                  dialogError =
                      e.toString().replaceFirst('Exception: ', '');
                });
              } finally {
                if (mounted) {
                  setState(() {
                    isSaving = false;
                  });
                }

                setDialogState(() {
                  dialogSaving = false;
                });
              }
            }

            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Account' : 'Add Account',
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        textCapitalization:
                        TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: userIdController,
                        decoration: const InputDecoration(
                          labelText: 'User ID *',
                          prefixIcon: Icon(Icons.badge_outlined),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address *',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: role,
                        decoration: const InputDecoration(
                          labelText: 'Role',
                          prefixIcon: Icon(Icons.school_outlined),
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'student',
                            child: Text('Student'),
                          ),
                          DropdownMenuItem(
                            value: 'professor',
                            child: Text('Professor'),
                          ),
                        ],
                        onChanged: dialogSaving
                            ? null
                            : (value) {
                          if (value != null) {
                            setDialogState(() {
                              role = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: courseController,
                        decoration: const InputDecoration(
                          labelText: 'Course (optional)',
                          prefixIcon: Icon(Icons.menu_book_outlined),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: semesterController,
                        decoration: const InputDecoration(
                          labelText: 'Semester (optional)',
                          prefixIcon: Icon(Icons.calendar_month),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (!isEditing) ...[
                        const SizedBox(height: 14),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Initial Password *',
                            helperText: 'Minimum 8 characters',
                            prefixIcon: Icon(Icons.lock_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                      if (dialogError.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            dialogError,
                            style: const TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: dialogSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: dialogSaving
                      ? null
                      : () {
                    submitForm();
                  },
                  child: dialogSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : Text(isEditing ? 'Save Changes' : 'Create'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    userIdController.dispose();
    emailController.dispose();
    courseController.dispose();
    semesterController.dispose();
    passwordController.dispose();
  }

  // Delete an account after confirmation.
  Future<void> deleteUser(
      Map<String, dynamic> user,
      ) async {
    final name = valueOf(user['full_name']);
    final id = user['id'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Account?'),
          content: Text(
            'Are you sure you want to delete "$name"? '
                'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isSaving = true;
    });

    try {
      await sendRequest(
        file: 'admin_delete_user.php',
        body: {'id': id},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name was deleted successfully.')),
      );

      await loadUsers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // Summary card shown at the top of the dashboard.
  Widget _statCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Account card. There is only ONE isThreeLine argument here.
  Widget _userCard(Map<String, dynamic> user) {
    final role = valueOf(user['role']).toLowerCase();
    final isStudent = role == 'student';

    final name = valueOf(user['full_name']);
    final userId = valueOf(user['user_id']);
    final email = valueOf(user['email']);
    final course = valueOf(user['course']);
    final semester = valueOf(user['semester']);

    final details = <String>[
      'ID: $userId',
      email,
      if (course.isNotEmpty) 'Course: $course',
      if (semester.isNotEmpty) 'Semester: $semester',
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: isStudent
              ? Colors.blue.withValues(alpha: 0.12)
              : Colors.deepPurple.withValues(alpha: 0.12),
          child: Icon(
            isStudent ? Icons.school : Icons.person_outline,
            color: isStudent ? Colors.blue : Colors.deepPurple,
          ),
        ),
        title: Text(
          name.isEmpty ? 'Unnamed Account' : name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(details.join('\n')),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'Account actions',
          enabled: !isSaving,
          onSelected: (value) {
            if (value == 'edit') {
              showUserDialog(user: user);
            } else if (value == 'delete') {
              deleteUser(user);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 20),
                  SizedBox(width: 10),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage.isNotEmpty && users.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 54,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load accounts',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: loadUsers,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final displayedUsers = filteredUsers;

    return RefreshIndicator(
      onRefresh: loadUsers,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Manage University Accounts',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Create, view, update, and delete student or professor accounts.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 18),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;

              final cards = [
                _statCard(
                  title: 'Total Accounts',
                  count: users.length,
                  icon: Icons.people_outline,
                  color: Colors.deepPurple,
                ),
                _statCard(
                  title: 'Students',
                  count: studentCount,
                  icon: Icons.school_outlined,
                  color: Colors.blue,
                ),
                _statCard(
                  title: 'Professors',
                  count: professorCount,
                  icon: Icons.person_outline,
                  color: Colors.orange,
                ),
              ];

              if (isWide) {
                return Row(
                  children: cards
                      .map(
                        (card) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: card,
                      ),
                    ),
                  )
                      .toList(),
                );
              }

              return Column(children: cards);
            },
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Accounts',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh accounts',
                onPressed: isSaving ? null : loadUsers,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            children: [
              for (final role in ['All', 'student', 'professor'])
                ChoiceChip(
                  label: Text(
                    role == 'All'
                        ? 'All'
                        : role[0].toUpperCase() + role.substring(1),
                  ),
                  selected: selectedRole == role,
                  onSelected: isSaving
                      ? null
                      : (_) {
                    setState(() {
                      selectedRole = role;
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: 14),

          if (errorMessage.isNotEmpty) ...[
            Text(
              errorMessage,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 10),
          ],

          if (displayedUsers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 50,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    users.isEmpty
                        ? 'No student or professor accounts found.'
                        : 'No accounts found for this role.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...displayedUsers.map(_userCard),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CampusHub Admin',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: isSaving ? null : loadUsers,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isSaving ? null : () => showUserDialog(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Account'),
      ),
    );
  }
}
