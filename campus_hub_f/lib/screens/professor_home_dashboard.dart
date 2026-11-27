
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../professor_materials_screen.dart';
import 'community_chat_screen.dart';
import 'user_search_screen.dart';

class ProfessorHomeDashboard extends StatefulWidget {
  const ProfessorHomeDashboard({super.key});

  @override
  State<ProfessorHomeDashboard> createState() =>
      _ProfessorHomeDashboardState();
}

class _ProfessorHomeDashboardState
    extends State<ProfessorHomeDashboard> {
  static const String apiUrl =
      'http://localhost/campushub_api/create_announcement.php';

  static const Color navy = Color(0xFF00236F);
  static const Color purple = Color(0xFF7C3AED);
  static const Color background = Color(0xFFFAF8FF);

  final titleController = TextEditingController();
  final messageController = TextEditingController();

  bool isPublishing = false;
  int selectedIndex = 0;

  Map<String, dynamic> user = {};

  final List<String> pageTitles = [
    'Announcements',
    'Study Materials',
    'Chats & Messages',
    'My Profile',
    'Community',
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('user_data');

    if (value != null) {
      try {
        final decoded = jsonDecode(value);

        if (decoded is Map && mounted) {
          setState(() {
            user = Map<String, dynamic>.from(decoded);
          });
        }
      } catch (_) {
        // Keep the default user information.
      }
    }
  }

  Future<void> _publish() async {
    final title = titleController.text.trim();
    final message = messageController.text.trim();

    if (title.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter both an announcement title and message.',
          ),
        ),
      );
      return;
    }

    setState(() => isPublishing = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please sign in again.');
      }

      final response = await http
          .post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'title': title,
          'message': message,
        }),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (data is! Map) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 201 || data['success'] != true) {
        throw Exception(
          data['message']?.toString() ??
              'Announcement could not be published.',
        );
      }

      titleController.clear();
      messageController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Announcement published to your university!'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isPublishing = false);
      }
    }
  }

  Widget _buildAnnouncementPage() {
    final name = user['full_name']?.toString() ?? 'Professor';
    final university =
        user['university']?.toString() ?? 'Your university';

    return ListView(
      key: const PageStorageKey('announcements'),
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.school,
                color: Color(0xFFFFB77D),
                size: 34,
              ),
              const SizedBox(height: 12),
              Text(
                'Welcome, $name',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                university,
                style: const TextStyle(color: Color(0xFFB6C4FF)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Publish an announcement for students at your university.',
                style: TextStyle(
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Create announcement',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF131B2E),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: titleController,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: 'Announcement title',
            hintText: 'e.g. Mid-semester exam timetable',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.campaign),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: messageController,
          minLines: 5,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Announcement details',
            hintText: 'Write the details students need…',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
            prefixIcon: Icon(Icons.description_outlined),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: isPublishing ? null : _publish,
            icon: isPublishing
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.send),
            label: Text(
              isPublishing
                  ? 'Publishing…'
                  : 'Publish announcement',
            ),
            style: FilledButton.styleFrom(backgroundColor: navy),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Announcements are saved to MySQL and are visible to '
              'authenticated students whose university matches yours.',
          style: TextStyle(
            color: Color(0xFF444651),
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePage() {
    final name = user['full_name']?.toString() ?? 'Professor';
    final university =
        user['university']?.toString() ?? 'Not available';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: purple.withValues(alpha: 0.12),
            child: const Icon(
              Icons.person,
              size: 52,
              color: purple,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'PROFESSOR',
            style: TextStyle(
              color: purple,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _profileDetail(
          Icons.badge_outlined,
          'User ID',
          user['user_id']?.toString() ?? 'Not available',
        ),
        _profileDetail(
          Icons.email_outlined,
          'Email',
          user['email']?.toString() ?? 'Not available',
        ),
        _profileDetail(
          Icons.account_balance_outlined,
          'University',
          university,
        ),
        _profileDetail(
          Icons.menu_book_outlined,
          'Course',
          user['course']?.toString() ?? 'Not available',
        ),
        _profileDetail(
          Icons.school_outlined,
          'Semester',
          user['semester']?.toString() ?? 'Not available',
        ),
      ],
    );
  }

  Widget _profileDetail(
      IconData icon,
      String label,
      String value,
      ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: purple),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202638),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return _buildAnnouncementPage();
      case 1:
        return const ProfessorMaterialsScreen();
      case 2:
        return const UserSearchScreen();
      case 3:
        return _buildProfilePage();
      case 4:
        return const CommunityChatScreen();
      default:
        return _buildAnnouncementPage();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'CampusHub • ${pageTitles[selectedIndex]}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(child: _buildSelectedPage()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: purple.withValues(alpha: 0.12),
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Announcement',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Materials',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Community',
          ),
        ],
      ),
    );
  }
}
