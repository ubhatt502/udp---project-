
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/chat_service.dart';
import 'private_chat_screen.dart';

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({super.key});

  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  Timer? _debounce;

  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _chats = [];

  bool _isLoading = false;
  bool _isLoadingChats = true;
  String? _searchError;
  String? _chatError;

  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color backgroundColor = Color(0xFFF6F4FF);

  bool get _isSearching =>
      _searchController.text.trim().length >= 2;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadChats() async {
    if (!mounted) return;

    setState(() {
      _isLoadingChats = true;
      _chatError = null;
    });

    try {
      final chats = await ChatService.getChatList();

      if (!mounted) return;

      setState(() {
        _chats = chats;
        _isLoadingChats = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingChats = false;
        _chatError =
            e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    if (value.trim().length < 2) {
      setState(() {
        _users = [];
        _isLoading = false;
        _searchError = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _searchError = null;
    });

    _debounce = Timer(
      const Duration(milliseconds: 400),
          () => _searchUsers(value.trim()),
    );
  }

  Future<void> _searchUsers(String query) async {
    try {
      final results = await ChatService.searchUsers(query);

      if (!mounted) return;

      setState(() {
        _users = results;
        _isLoading = false;
        _searchError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _users = [];
        _isLoading = false;
        _searchError =
            e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _openChat({
    required int userId,
    required String name,
    required String role,
    required String university,
  }) async {
    if (userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid user ID.')),
      );
      return;
    }

    // Check whether this person already has a conversation.
    final existingChat = _chats.any(
          (chat) =>
      int.tryParse(chat['user_id']?.toString() ?? '') ==
          userId,
    );

    // Read the logged-in user's university.
    String myUniversity = '';

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUserData = prefs.getString('user_data');

      if (savedUserData != null && savedUserData.isNotEmpty) {
        final decoded = jsonDecode(savedUserData);

        if (decoded is Map) {
          myUniversity =
              decoded['university']?.toString().trim() ?? '';
        }
      }
    } catch (_) {
      // The server will still validate the conversation.
    }

    final otherUniversity = university.trim();

    final sameUniversity =
        myUniversity.isNotEmpty &&
            otherUniversity.isNotEmpty &&
            myUniversity.toLowerCase() ==
                otherUniversity.toLowerCase();

    bool approved = false;

    // Ask only when starting a new cross-university conversation.
    if (!existingChat && !sameUniversity) {
      if (!mounted) return;

      final answer = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Different university'),
          content: Text(
            otherUniversity.isEmpty
                ? '$name has a different or unspecified university. '
                'Do you still want to chat with them?'
                : '$name belongs to $otherUniversity, which is '
                'different from your university. '
                'Do you still want to chat with them?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Yes, continue'),
            ),
          ],
        ),
      );

      // No or closing the dialog cancels the action.
      if (answer != true) return;

      approved = true;
    }

    if (!mounted) return;

    try {
      // The backend validates approval before opening the chat.
      await ChatService.startConversation(
        receiverId: userId,
        crossUniversityApproved: approved,
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PrivateChatScreen(
            otherUserId: userId,
            otherUserName: name,
            otherUserRole: role,
          ),
        ),
      );

      if (!mounted) return;

      await _loadChats();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  String _formatTime(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return '';
    }

    final parsed = DateTime.tryParse(value.toString());

    if (parsed == null) return '';

    final time = parsed.toLocal();
    final now = DateTime.now();

    if (time.year == now.year &&
        time.month == now.month &&
        time.day == now.day) {
      final hour =
      time.hour % 12 == 0 ? 12 : time.hour % 12;
      final minute =
      time.minute.toString().padLeft(2, '0');
      final period = time.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    return '${time.day}/${time.month}/${time.year}';
  }

  Widget _buildPersonTile({
    required String name,
    required String userId,
    required String role,
    required String university,
    required int databaseId,
    String? lastMessage,
    String? lastMessageTime,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 5,
        ),
        leading: CircleAvatar(
          backgroundColor:
          primaryPurple.withValues(alpha: 0.12),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : 'U',
            style: const TextStyle(
              color: primaryPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lastMessage != null &&
                lastMessage.isNotEmpty)
              Text(
                lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            else
              Text('$userId • ${role.toUpperCase()}'),
            if (university.isNotEmpty)
              Text(
                university,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        isThreeLine: true,
        trailing: lastMessageTime != null
            ? Text(
          _formatTime(lastMessageTime),
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        )
            : const Icon(
          Icons.chat_bubble_outline,
          color: primaryPurple,
        ),
        onTap: () {
          _openChat(
            userId: databaseId,
            name: name,
            role: role,
            university: university,
          );
        },
      ),
    );
  }

  Widget _buildRecentChats() {
    if (_isLoadingChats) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryPurple,
        ),
      );
    }

    if (_chatError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _chatError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadChats,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_chats.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 56,
              color: primaryPurple,
            ),
            SizedBox(height: 12),
            Text(
              'No conversations yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Search for a person above to start chatting.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadChats,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _chats.length,
        separatorBuilder: (_, __) =>
        const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final chat = _chats[index];

          return _buildPersonTile(
            name: chat['full_name']?.toString() ?? 'User',
            userId:
            chat['enrollment_id']?.toString() ?? '',
            role: chat['role']?.toString() ?? '',
            university:
            chat['university']?.toString() ?? '',
            databaseId: int.tryParse(
              chat['user_id']?.toString() ?? '',
            ) ??
                0,
            lastMessage:
            chat['last_message']?.toString(),
            lastMessageTime:
            chat['last_message_time']?.toString(),
          );
        },
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryPurple,
        ),
      );
    }

    if (_searchError != null) {
      return Center(
        child: Text(
          _searchError!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_users.isEmpty) {
      return const Center(
        child: Text('No users found.'),
      );
    }

    return ListView.separated(
      itemCount: _users.length,
      separatorBuilder: (_, __) =>
      const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final user = _users[index];

        final name =
            user['full_name']?.toString() ?? 'User';
        final enrollmentId =
            user['user_id']?.toString() ?? '';
        final role = user['role']?.toString() ?? '';
        final university =
            user['university']?.toString() ?? '';
        final databaseId = int.tryParse(
          user['id']?.toString() ?? '',
        );

        if (databaseId == null) {
          return const ListTile(
            title: Text('Invalid user ID.'),
          );
        }

        return _buildPersonTile(
          name: name,
          userId: enrollmentId,
          role: role,
          university: university,
          databaseId: databaseId,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          _isSearching ? 'Find People' : 'Chats',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF111827),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh chats',
            icon: const Icon(Icons.refresh),
            onPressed: _isSearching ? null : _loadChats,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search name or enrollment ID',
                prefixIcon: const Icon(
                  Icons.search,
                  color: primaryPurple,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_isSearching)
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Recent conversations',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: _isSearching
                  ? _buildSearchResults()
                  : _buildRecentChats(),
            ),
          ],
        ),
      ),
    );
  }
}
