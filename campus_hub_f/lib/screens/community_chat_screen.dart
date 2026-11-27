
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CommunityChatScreen extends StatefulWidget {
  const CommunityChatScreen({super.key});

  @override
  State<CommunityChatScreen> createState() =>
      _CommunityChatScreenState();
}

class _CommunityChatScreenState extends State<CommunityChatScreen> {
  // Use your computer's LAN IP instead of localhost when running
  // the app on a physical phone.
  static const String baseUrl = 'http://localhost/campushub_api/';

  static const Color navy = Color(0xFF111827);
  static const Color purple = Color(0xFF7C3AED);
  static const Color background = Color(0xFFF6F4FF);

  final TextEditingController messageController =
  TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<Map<String, dynamic>> messages = [];

  Timer? refreshTimer;
  bool loading = true;
  bool sending = false;
  String? errorMessage;
  String currentDatabaseId = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    loadMessages();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 4),
          (_) => loadMessages(silent: true),
    );
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString('user_data');

    if (savedUser == null) return;

    try {
      final decoded = jsonDecode(savedUser);

      if (decoded is Map) {
        final user = Map<String, dynamic>.from(decoded);

        if (mounted) {
          setState(() {
            currentDatabaseId = (user['id'] ?? '').toString();
          });
        }
      }
    } catch (_) {
      // Messages can still be displayed if user data is unavailable.
    }
  }

  Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> loadMessages({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await http
          .get(
        Uri.parse('${baseUrl}get_community_messages.php'),
        headers: await getHeaders(),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          data is! Map ||
          data['success'] != true) {
        throw Exception(
          data is Map
              ? (data['message'] ??
              'Could not load community messages.')
              .toString()
              : 'Invalid server response.',
        );
      }

      final rawMessages = data['messages'];
      final loadedMessages = rawMessages is List
          ? rawMessages
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList()
          : <Map<String, dynamic>>[];

      if (!mounted) return;

      setState(() {
        messages = loadedMessages;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      if (!silent || messages.isEmpty) {
        setState(() {
          errorMessage =
              error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (!silent && mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();

    if (message.isEmpty || sending) return;

    setState(() {
      sending = true;
      errorMessage = null;
    });

    try {
      final response = await http
          .post(
        Uri.parse('${baseUrl}send_community_message.php'),
        headers: await getHeaders(),
        body: jsonEncode({'message': message}),
      )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          data is! Map ||
          data['success'] != true) {
        throw Exception(
          data is Map
              ? (data['message'] ?? 'Message could not be sent.')
              .toString()
              : 'Invalid server response.',
        );
      }

      messageController.clear();
      await loadMessages();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message sent to your university community.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          errorMessage =
              error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => sending = false);
      }
    }
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'University Community',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF5B21B6),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => loadMessages(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh messages',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFF6F4FF),
            child: const Text(
              'Chat with students and professors from your university.',
              textAlign: TextAlign.center,
            ),
          ),
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          Expanded(child: _buildMessageList()),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Write a community message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : sendMessage,
                    icon: sending
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No messages yet. Start the conversation!',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final item = messages[index];

        final senderId = (item['sender_id'] ?? '').toString();
        final isMine = currentDatabaseId.isNotEmpty &&
            senderId == currentDatabaseId;

        final name = (item['sender_name'] ?? 'Member').toString();
        final role = (item['sender_role'] ?? '').toString();
        final message = (item['message'] ?? '').toString();
        final time = (item['created_at'] ?? '').toString();

        return Align(
          alignment:
          isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.82,
            ),
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMine
                  ? const Color(0xFFEDE9FE)
                  : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: purple.withValues(alpha: 0.10),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMine
                      ? 'You'
                      : '$name${role.isEmpty ? '' : ' • $role'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5B21B6),
                  ),
                ),
                const SizedBox(height: 5),
                Text(message),
                if (time.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
