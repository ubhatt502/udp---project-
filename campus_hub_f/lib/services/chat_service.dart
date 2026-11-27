
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatService {
  static const String baseUrl =
      'http://localhost/campushub_api';

  static Future<List<Map<String, dynamic>>> searchUsers(
      String query,
      ) async {
    final search = query.trim();

    if (search.length < 1) {
      return [];
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception(
        'Login token not found. Please log in again.',
      );
    }

    final uri = Uri.parse(
      '$baseUrl/search_users.php',
    ).replace(
      queryParameters: {'q': search},
    );

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'The server returned an invalid response.',
      );
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected server response.');
    }

    if (response.statusCode != 200 ||
        data['success'] != true) {
      throw Exception(
        data['message']?.toString() ??
            'Could not search users.',
      );
    }

    final results = data['users'];

    if (results is! List) {
      throw Exception('Invalid user list from server.');
    }

    return results
        .whereType<Map>()
        .map(
          (user) => Map<String, dynamic>.from(user),
    )
        .toList();
  }
  static Future<void> sendMessage({
    required int receiverId,
    required String message,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/send_message.php'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'receiver_id': receiverId,
        'message': message.trim(),
      }),
    );

    final dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected server response.');
    }

    if (response.statusCode != 200 ||
        data['success'] != true) {
      throw Exception(
        data['message']?.toString() ??
            'Could not send message.',
      );
    }
  }

  static Future<List<Map<String, dynamic>>> getMessages({
    required int otherUserId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final uri = Uri.parse(
      '$baseUrl/get_messages.php',
    ).replace(
      queryParameters: {
        'user_id': otherUserId.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected server response.');
    }

    if (response.statusCode != 200 ||
        data['success'] != true) {
      throw Exception(
        data['message']?.toString() ??
            'Could not load messages.',
      );
    }

    final messages = data['messages'];

    if (messages is! List) {
      throw Exception('Invalid messages from server.');
    }

    return messages
        .whereType<Map>()
        .map(
          (item) => Map<String, dynamic>.from(item),
    )
        .toList();
  }
  static Future<int> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');

    if (userData == null || userData.isEmpty) {
      throw Exception('User information not found. Please log in again.');
    }

    final dynamic user;

    try {
      user = jsonDecode(userData);
    } catch (_) {
      throw Exception('Saved user information is invalid.');
    }

    if (user is! Map<String, dynamic> || user['id'] == null) {
      throw Exception('User ID not found. Please log in again.');
    }

    final id = int.tryParse(user['id'].toString());

    if (id == null) {
      throw Exception('Saved user ID is invalid.');
    }

    return id;
  }

  static Future<List<Map<String, dynamic>>> getChatList() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/chat_list.php'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected response from the server.');
    }

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(
        data['message']?.toString() ?? 'Could not load chats.',
      );
    }

    final chats = data['chats'];

    if (chats is! List) {
      throw Exception('The chat list format is incorrect.');
    }

    return chats
        .whereType<Map>()
        .map((chat) => Map<String, dynamic>.from(chat))
        .toList();
  }

  static Future<void> startConversation({
    required int receiverId,
    bool crossUniversityApproved = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/start_conversation.php'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'receiver_id': receiverId,
        'cross_university_approved': crossUniversityApproved,
      }),
    );

    final dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected server response.');
    }

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(
        data['message']?.toString() ??
            'Could not start the conversation.',
      );
    }
  }
}
