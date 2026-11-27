
import 'dart:async';

import 'package:flutter/material.dart';
import '../services/chat_service.dart';

class PrivateChatScreen extends StatefulWidget {
final int otherUserId;
final String otherUserName;
final String otherUserRole;

const PrivateChatScreen({
super.key,
required this.otherUserId,
required this.otherUserName,
required this.otherUserRole,
});

@override
State<PrivateChatScreen> createState() =>
_PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
final TextEditingController _messageController =
TextEditingController();

final ScrollController _scrollController = ScrollController();

List<Map<String, dynamic>> _messages = [];
int? _currentUserId;
bool _isLoading = true;
bool _isSending = false;
String? _errorMessage;
Timer? _refreshTimer;

static const Color primaryPurple = Color(0xFF7C3AED);
static const Color backgroundColor = Color(0xFFF6F4FF);

@override
void initState() {
  super.initState();

  _loadCurrentUserAndMessages();

  _refreshTimer = Timer.periodic(
    const Duration(seconds: 3),
        (_) => _loadMessages(showLoader: false),
  );
}

Future<void> _loadCurrentUserAndMessages() async {
  try {
    final id = await ChatService.getCurrentUserId();

    if (!mounted) return;

    setState(() {
      _currentUserId = id;
    });

    await _loadMessages();
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );
    });
  }
}
@override
void dispose() {
_refreshTimer?.cancel();
_messageController.dispose();
_scrollController.dispose();
super.dispose();
}

Future<void> _loadMessages({
bool showLoader = true,
}) async {
if (showLoader && mounted) {
setState(() {
_isLoading = true;
_errorMessage = null;
});
}

try {
final messages = await ChatService.getMessages(
otherUserId: widget.otherUserId,
);

if (!mounted) return;

setState(() {
_messages = messages;
_isLoading = false;
_errorMessage = null;
});

WidgetsBinding.instance.addPostFrameCallback((_) {
if (_scrollController.hasClients) {
_scrollController.jumpTo(
_scrollController.position.maxScrollExtent,
);
}
});
} catch (e) {
if (!mounted) return;

setState(() {
_isLoading = false;
_errorMessage = e.toString().replaceFirst(
'Exception: ',
'',
);
});
}
}

Future<void> _sendMessage() async {
final message = _messageController.text.trim();

if (message.isEmpty || _isSending) return;

setState(() {
_isSending = true;
_errorMessage = null;
});

try {
await ChatService.sendMessage(
receiverId: widget.otherUserId,
message: message,
);

if (!mounted) return;

_messageController.clear();

await _loadMessages(showLoader: false);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
e.toString().replaceFirst('Exception: ', ''),
),
),
);
} finally {
if (mounted) {
setState(() {
_isSending = false;
});
}
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: backgroundColor,
appBar: AppBar(
backgroundColor: const Color(0xFF111827),
iconTheme: const IconThemeData(color: Colors.white),
title: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
widget.otherUserName,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
fontSize: 18,
),
),
Text(
widget.otherUserRole.toUpperCase(),
style: const TextStyle(
color: Colors.white70,
fontSize: 11,
),
),
],
),
actions: [
IconButton(
tooltip: 'Refresh messages',
onPressed: () => _loadMessages(),
icon: const Icon(
Icons.refresh,
color: Colors.white,
),
),
],
),
body: Column(
children: [
Expanded(
child: _buildMessageList(),
),
_buildMessageInput(),
],
),
);
}

Widget _buildMessageList() {
if (_isLoading) {
return const Center(
child: CircularProgressIndicator(
color: primaryPurple,
),
);
}

if (_errorMessage != null && _messages.isEmpty) {
return Center(
child: Padding(
padding: const EdgeInsets.all(20),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Text(
_errorMessage!,
textAlign: TextAlign.center,
style: const TextStyle(color: Colors.red),
),
const SizedBox(height: 12),
ElevatedButton(
onPressed: () => _loadMessages(),
child: const Text('Try again'),
),
],
),
),
);
}

if (_messages.isEmpty) {
return const Center(
child: Padding(
padding: EdgeInsets.all(24),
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
'No messages yet',
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
SizedBox(height: 6),
Text(
'Send a message to start this conversation.',
textAlign: TextAlign.center,
),
],
),
),
);
}

return ListView.builder(
controller: _scrollController,
padding: const EdgeInsets.all(16),
itemCount: _messages.length,
itemBuilder: (context, index) {
final item = _messages[index];

// Your authentication API returns the logged-in user's ID.
// Compare it with sender_id to identify your own messages.
// The current ID is supplied through the helper below.
final isMine = _isMyMessage(item['sender_id']);

return Align(
alignment: isMine
? Alignment.centerRight
    : Alignment.centerLeft,
child: Container(
constraints: BoxConstraints(
maxWidth: MediaQuery.of(context).size.width * 0.78,
),
margin: const EdgeInsets.only(bottom: 10),
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 10,
),
decoration: BoxDecoration(
color: isMine ? primaryPurple : Colors.white,
borderRadius: BorderRadius.circular(16),
border: isMine
? null
    : Border.all(color: Colors.black12),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Text(
item['message']?.toString() ?? '',
style: TextStyle(
color: isMine ? Colors.white : Colors.black87,
fontSize: 15,
),
),
const SizedBox(height: 5),
Text(
item['created_at']?.toString() ?? '',
style: TextStyle(
color: isMine ? Colors.white70 : Colors.black45,
fontSize: 10,
),
),
],
),
),
);
},
);
}

// Filled in using the authenticated user's ID in the next step.
  bool _isMyMessage(dynamic senderId) {
    return _currentUserId != null &&
        int.tryParse(senderId.toString()) == _currentUserId;
  }

Widget _buildMessageInput() {
return SafeArea(
child: Container(
padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
color: Colors.white,
child: Row(
children: [
Expanded(
child: TextField(
controller: _messageController,
minLines: 1,
maxLines: 4,
textCapitalization: TextCapitalization.sentences,
decoration: InputDecoration(
hintText: 'Type a message...',
filled: true,
fillColor: backgroundColor,
contentPadding: const EdgeInsets.symmetric(
horizontal: 16,
vertical: 12,
),
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(24),
borderSide: BorderSide.none,
),
),
onSubmitted: (_) => _sendMessage(),
),
),
const SizedBox(width: 8),
IconButton.filled(
onPressed: _isSending ? null : _sendMessage,
style: IconButton.styleFrom(
backgroundColor: primaryPurple,
foregroundColor: Colors.white,
),
icon: _isSending
? const SizedBox(
width: 20,
height: 20,
child: CircularProgressIndicator(
strokeWidth: 2,
color: Colors.white,
),
)
    : const Icon(Icons.send),
),
],
),
),
);
}
}
