
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'authentication_screen.dart';
import 'user_search_screen.dart';
import 'community_chat_screen.dart';

const String announcementsApiUrl =
    'http://localhost/campushub_api/get_announcements.php';
const String materialsApiUrl =
    'http://localhost/campushub_api/get_materials.php';

const Color primaryPurple = Color(0xFF7C3AED);
const Color darkPurple = Color(0xFF5B21B6);
const Color navy = Color(0xFF111827);
const Color backgroundColor = Color(0xFFF6F4FF);

class StudentHomeDashboard extends StatefulWidget {
  const StudentHomeDashboard({super.key});

  @override
  State<StudentHomeDashboard> createState() =>
      _StudentHomeDashboardState();
}

class _StudentHomeDashboardState extends State<StudentHomeDashboard> {
  int selectedBottomIndex = 0;
  String selectedCategory = 'All';

  String studentName = 'Student';
  String universityName = '';
  Map<String, dynamic> studentData = {};

  bool isLoadingAnnouncements = true;
  bool isLoadingMaterials = true;

  String announcementError = '';
  String materialError = '';

  final TextEditingController searchController =
  TextEditingController();

  List<Map<String, dynamic>> announcements = [];
  List<Map<String, dynamic>> materials = [];

  final List<String> categories = [
    'All',
    'Notes',
    'Previous Papers',
    'Syllabus',
    'PPTs',
    'Timetable',
    'Videos',
  ];

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString('user_data');

    if (savedUser != null && savedUser.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedUser);

        if (decoded is Map) {
          final user = Map<String, dynamic>.from(decoded);

          if (mounted) {
            setState(() {
              studentData = user;
              studentName =
                  (user['full_name'] ?? user['name'] ?? 'Student')
                      .toString();
              universityName =
                  (user['university'] ?? '').toString();
            });
          }
        }
      } catch (_) {
        // Continue using the saved token.
      }
    }

    return prefs.getString('auth_token');
  }

  Future<void> loadDashboardData() async {
    await Future.wait([
      loadAnnouncements(),
      loadMaterials(),
    ]);
  }

  Future<void> loadAnnouncements() async {
    if (mounted) {
      setState(() {
        isLoadingAnnouncements = true;
        announcementError = '';
      });
    }

    try {
      final token = await _getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Please log in again to view announcements.');
      }

      final response = await http
          .get(
        Uri.parse(announcementsApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded is Map &&
          decoded['success'] == true) {
        final data = decoded['announcements'];

        if (mounted) {
          setState(() {
            announcements = data is List
                ? data
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
                : [];
          });
        }
      } else {
        throw Exception(
          decoded is Map
              ? (decoded['message'] ?? 'Could not load announcements.')
              .toString()
              : 'Could not load announcements.',
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          announcementError =
              error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => isLoadingAnnouncements = false);
      }
    }
  }

  Future<void> loadMaterials() async {
    if (mounted) {
      setState(() {
        isLoadingMaterials = true;
        materialError = '';
      });
    }

    try {
      final token = await _getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Please log in again to view study materials.');
      }

      final response = await http
          .get(
        Uri.parse(materialsApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded is Map &&
          decoded['success'] == true) {
        final data = decoded['materials'];

        if (mounted) {
          setState(() {
            materials = data is List
                ? data
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
                : [];
          });
        }
      } else {
        throw Exception(
          decoded is Map
              ? (decoded['message'] ?? 'Could not load study materials.')
              .toString()
              : 'Could not load study materials.',
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          materialError =
              error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => isLoadingMaterials = false);
      }
    }
  }

  List<Map<String, dynamic>> get filteredMaterials {
    final query = searchController.text.trim().toLowerCase();

    return materials.where((item) {
      final title = (item['title'] ?? '').toString().toLowerCase();
      final subject = (item['subject'] ?? '').toString().toLowerCase();
      final description =
      (item['description'] ?? '').toString().toLowerCase();
      final fileName = _fileName(item).toLowerCase();

      final matchesSearch = query.isEmpty ||
          title.contains(query) ||
          subject.contains(query) ||
          description.contains(query) ||
          fileName.contains(query);

      final type = _materialType(item);

      final matchesCategory = selectedCategory == 'All' ||
          (selectedCategory == 'Notes' && type == 'Notes') ||
          (selectedCategory == 'PPTs' && type == 'PPTs') ||
          (selectedCategory == 'Syllabus' && type == 'Syllabus') ||
          (selectedCategory == 'Previous Papers' &&
              type == 'Previous Papers') ||
          (selectedCategory == 'Timetable' && type == 'Timetable') ||
          (selectedCategory == 'Videos' && type == 'Videos');

      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Map<String, dynamic>> get filteredAnnouncements {
    final query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) return announcements;

    return announcements.where((item) {
      final title = (item['title'] ?? '').toString().toLowerCase();
      final message = (item['message'] ??
          item['description'] ??
          item['content'] ??
          '')
          .toString()
          .toLowerCase();

      return title.contains(query) || message.contains(query);
    }).toList();
  }

  String _fileName(Map<String, dynamic> item) {
    final name = (item['file_name'] ??
        item['filename'] ??
        item['original_name'] ??
        '')
        .toString()
        .trim();

    if (name.isNotEmpty) return name;

    return (item['file_path'] ?? '').toString().split('/').last;
  }

  String _materialType(Map<String, dynamic> item) {
    // Prefer the category returned by the API, when available.
    final category = (item['category'] ?? '').toString().trim();
    final normalizedCategory = category.toLowerCase();

    if (normalizedCategory.contains('previous') ||
        normalizedCategory.contains('paper') ||
        normalizedCategory.contains('exam')) {
      return 'Previous Papers';
    }
    if (normalizedCategory.contains('syllabus')) return 'Syllabus';
    if (normalizedCategory.contains('timetable') ||
        normalizedCategory.contains('time table')) {
      return 'Timetable';
    }
    if (normalizedCategory.contains('ppt') ||
        normalizedCategory.contains('presentation')) {
      return 'PPTs';
    }
    if (normalizedCategory.contains('video')) return 'Videos';
    if (normalizedCategory.contains('note')) return 'Notes';

    final fileName = _fileName(item).toLowerCase();
    final title = (item['title'] ?? '').toString().toLowerCase();
    final path = (item['file_path'] ?? '').toString().toLowerCase();
    final fullName = '$fileName $path';

    if (fullName.contains('.ppt')) return 'PPTs';

    if (fullName.contains('.mp4') ||
        fullName.contains('.mov') ||
        fullName.contains('.webm') ||
        title.contains('video')) {
      return 'Videos';
    }

    if (title.contains('syllabus')) return 'Syllabus';
    if (title.contains('timetable') || title.contains('time table')) {
      return 'Timetable';
    }

    if (title.contains('previous paper') ||
        title.contains('previous exam') ||
        title.contains('question paper') ||
        title.contains('question paper')) {
      return 'Previous Papers';
    }

    return 'Notes';
  }

  Future<void> _openMaterial(Map<String, dynamic> item) async {
    final rawPath = (item['file_path'] ?? '').toString().trim();

    if (rawPath.isEmpty) {
      _showMessage('The file path is missing from the server.');
      return;
    }

    final normalizedPath = rawPath.replaceAll('\\', '/');

    if (normalizedPath.startsWith('//') ||
        normalizedPath.contains('://') ||
        normalizedPath.split('/').contains('..')) {
      _showMessage('The file path returned by the server is invalid.');
      return;
    }

    final relativePath = normalizedPath.replaceFirst(RegExp(r'^/+'), '');
    final fileUri = Uri.parse('http://localhost/campushub_api/').resolve(
      relativePath.split('/').map(Uri.encodeComponent).join('/'),
    );

    try {
      final opened = await launchUrl(
        fileUri,
        mode: LaunchMode.platformDefault,
      );

      if (!opened) {
        _showMessage('Could not open the file. Check that it exists.');
      }
    } catch (error) {
      _showMessage('Unable to open the file: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _refreshDashboard() async {
    await loadDashboardData();
  }

  void _openUserSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const UserSearchScreen(),
      ),
    );
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Are you sure you want to log out of CampusHub?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AuthenticationScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: selectedBottomIndex == 0
          ? SafeArea(
        child: RefreshIndicator(
          color: primaryPurple,
          onRefresh: _refreshDashboard,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _buildHeader(),
              const SizedBox(height: 22),
              _buildWelcomeCard(),
              const SizedBox(height: 22),
              _buildSearchBar(),
              const SizedBox(height: 26),
              _buildSectionHeading(
                'Announcements',
                subtitle: 'Updates from your professors',
                actionText: 'Refresh',
                onAction: loadAnnouncements,
              ),
              const SizedBox(height: 12),
              _buildAnnouncementsSection(),
              const SizedBox(height: 26),
              _buildSectionHeading(
                'Study materials',
                subtitle: 'Documents shared by your professors',
                actionText: 'Refresh',
                onAction: loadMaterials,
              ),
              const SizedBox(height: 14),
              _buildCategories(),
              const SizedBox(height: 16),
              _buildMaterialsSection(),
              const SizedBox(height: 26),
              _buildUniversityCard(),
              const SizedBox(height: 22),
              _buildDeadlinesCard(),
              const SizedBox(height: 22),
              _buildSupportCard(),
            ],
          ),
        ),
      )
          : _buildOtherPage(),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: primaryPurple.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: primaryPurple,
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CampusHub',
                style: TextStyle(
                  color: navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Your campus, connected',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Find people',
          onPressed: _openUserSearch,
          icon: const Icon(Icons.people_outline_rounded,
              color: primaryPurple),
        ),
        IconButton(
          tooltip: 'Refresh dashboard',
          onPressed: _refreshDashboard,
          icon: const Icon(Icons.refresh_rounded, color: navy),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => setState(() => selectedBottomIndex = 3),
          child: CircleAvatar(
            radius: 21,
            backgroundColor: Colors.white,
            child: Text(
              studentName.isNotEmpty
                  ? studentName.substring(0, 1).toUpperCase()
                  : 'S',
              style: const TextStyle(
                color: primaryPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryPurple, darkPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STUDENT DASHBOARD',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Welcome back, $studentName!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Stay updated with announcements and learning resources.',
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
          ),
          if (universityName.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      universityName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search announcements or materials...',
        hintStyle: const TextStyle(color: Colors.black45, fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: primaryPurple),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
          onPressed: () {
            searchController.clear();
            setState(() {});
          },
          icon: const Icon(Icons.close_rounded),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: primaryPurple, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildSectionHeading(
      String title, {
        required String subtitle,
        String? actionText,
        VoidCallback? onAction,
      }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
        if (actionText != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionText,
              style: const TextStyle(
                color: primaryPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAnnouncementsSection() {
    if (isLoadingAnnouncements) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(color: primaryPurple),
        ),
      );
    }

    if (announcementError.isNotEmpty) {
      return _buildMessageCard(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load announcements',
        message: announcementError,
        buttonText: 'Try again',
        onPressed: loadAnnouncements,
      );
    }

    final items = filteredAnnouncements;

    if (items.isEmpty) {
      return _buildMessageCard(
        icon: Icons.campaign_outlined,
        title: 'No announcements yet',
        message: searchController.text.isNotEmpty
            ? 'Try another search term.'
            : 'New announcements from your professors will appear here.',
      );
    }

    return Column(
      children: items.map(_buildAnnouncementCard).toList(),
    );
  }

  Widget _buildAnnouncementCard(Map<String, dynamic> item) {
    final title = (item['title'] ?? 'Announcement').toString();
    final message = (item['message'] ??
        item['description'] ??
        item['content'] ??
        '')
        .toString();
    final date = (item['created_at'] ?? '').toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4DB),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Color(0xFFB7791F),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                if (message.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    message,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
                if (date.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  Text(
                    date,
                    style: const TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) {
              setState(() => selectedCategory = category);
            },
            selectedColor: primaryPurple,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected ? primaryPurple : Colors.grey.shade200,
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : navy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMaterialsSection() {
    if (isLoadingMaterials) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(color: primaryPurple),
        ),
      );
    }

    if (materialError.isNotEmpty) {
      return _buildMessageCard(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load study materials',
        message: materialError,
        buttonText: 'Try again',
        onPressed: loadMaterials,
      );
    }

    final items = filteredMaterials;

    if (items.isEmpty) {
      return _buildMessageCard(
        icon: Icons.folder_open_rounded,
        title: 'No study materials found',
        message: searchController.text.isNotEmpty ||
            selectedCategory != 'All'
            ? 'Try changing the search text or category.'
            : 'Materials uploaded by professors will appear here.',
      );
    }

    return Column(
      children: items.map(_buildMaterialCard).toList(),
    );
  }

  Widget _buildMaterialCard(Map<String, dynamic> item) {
    final title = (item['title'] ?? 'Study material').toString();
    final subject = (item['subject'] ?? '').toString();
    final description = (item['description'] ?? '').toString();
    final fileName = _fileName(item);
    final type = _materialType(item);

    IconData fileIcon = Icons.description_rounded;

    if (type == 'PPTs') {
      fileIcon = Icons.slideshow_rounded;
    } else if (type == 'Videos') {
      fileIcon = Icons.play_circle_outline_rounded;
    } else if (type == 'Previous Papers') {
      fileIcon = Icons.assignment_rounded;
    } else if (type == 'Syllabus') {
      fileIcon = Icons.menu_book_rounded;
    } else if (type == 'Timetable') {
      fileIcon = Icons.calendar_month_rounded;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAE7F2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF24104F).withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEDE9FE), Color(0xFFF5F3FF)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(fileIcon, color: primaryPurple, size: 27),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    if (subject.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        subject,
                        style: const TextStyle(
                          color: primaryPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFFF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  type,
                  style: const TextStyle(
                    color: darkPurple,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (description.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              description,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
          if (fileName.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FC),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 18,
                    color: Colors.black54,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () => _openMaterial(item),
              icon: const Icon(Icons.visibility_rounded, size: 17),
              label: const Text(
                'Open document',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageCard({
    required IconData icon,
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: primaryPurple),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          if (buttonText != null && onPressed != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onPressed,
              child: Text(buttonText),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUniversityCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEBFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: primaryPurple,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your university',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  universityName.isEmpty
                      ? 'University not available'
                      : universityName,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Your university community',
                  style: TextStyle(color: Colors.black54, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlinesCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_note_rounded, color: primaryPurple),
              SizedBox(width: 9),
              Text(
                'Stay organized',
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Check your professor announcements regularly for exam dates, '
                'assignment deadlines, and timetable updates.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CampusHubAssistantScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: navy,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 38,
            ),
            SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CampusHub AI Assistant',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Tap for help with study materials, announcements, '
                        'and campus resources.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white70,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherPage() {
    switch (selectedBottomIndex) {
      case 1:
        return SafeArea(
          child: RefreshIndicator(
            color: primaryPurple,
            onRefresh: loadMaterials,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Study Materials',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Find notes, syllabus, previous papers and more.',
                ),
                const SizedBox(height: 20),
                _buildSearchBar(),
                const SizedBox(height: 20),
                _buildCategories(),
                const SizedBox(height: 20),
                _buildMaterialsSection(),
              ],
            ),
          ),
        );

      case 2:
        return const UserSearchScreen();

      case 3:
        return _buildStudentProfilePage();

      case 4:
        return const CommunityChatScreen();

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStudentProfilePage() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: primaryPurple.withValues(alpha: 0.12),
              child: const Icon(
                Icons.person,
                size: 48,
                color: primaryPurple,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              studentName,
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
              'STUDENT PROFILE',
              style: TextStyle(
                color: primaryPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _profileDetail('User ID', studentData['user_id'],
              Icons.badge_outlined),
          _profileDetail(
              'Email', studentData['email'], Icons.email_outlined),
          _profileDetail(
              'University',
              studentData['university'],
              Icons.account_balance_outlined),
          _profileDetail('Course', studentData['course'],
              Icons.menu_book_outlined),
          _profileDetail('Semester', studentData['semester'],
              Icons.school_outlined),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileDetail(String label, dynamic value, IconData icon) {
    final text = value?.toString().trim() ?? '';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: primaryPurple),
        title: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          text.isEmpty ? 'Not available' : text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: navy,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return NavigationBar(
      selectedIndex: selectedBottomIndex,
      onDestinationSelected: (index) {
        setState(() {
          selectedBottomIndex = index;

          if (index == 1) {
            selectedCategory = 'All';
            searchController.clear();
          }
        });
      },
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEDE9FE),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book_rounded),
          label: 'Materials',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline_rounded),
          selectedIcon: Icon(Icons.chat_bubble_rounded),
          label: 'Chats',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups_rounded),
          label: 'Community',
        ),
      ],
    );
  }
}

// Built-in CampusHub help screen.
// This is not connected to a live AI model or external AI API.
class CampusHubAssistantScreen extends StatelessWidget {
  const CampusHubAssistantScreen({super.key});

  static const Map<String, String> answers = {
    'Announcements':
    'Open Home to view announcements shared by your professors. '
        'Use Refresh to fetch the latest updates from the server.',
    'Study materials':
    'Open Materials from the bottom navigation. Choose a category '
        'or search for a document, then tap Open document.',
    'Private chats':
    'Open Chats and search for a user to start or continue a '
        'private conversation.',
    'My profile':
    'Open Profile to see your saved student information. '
        'Use Log out to end your session.',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('CampusHub Assistant'),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 34,
            backgroundColor: Color(0xFFEDE9FE),
            child: Icon(
              Icons.smart_toy_rounded,
              size: 36,
              color: primaryPurple,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'How can I help you?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose a topic to get help using CampusHub.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          ...answers.entries.map(
                (entry) => Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: primaryPurple,
                ),
                title: Text(
                  entry.key,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                ),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(entry.key),
                      content: Text(entry.value),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'This version provides built-in help. Connecting a real AI '
                'assistant requires an AI service and backend.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
