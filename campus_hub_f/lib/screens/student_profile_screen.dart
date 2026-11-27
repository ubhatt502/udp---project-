import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudentProfileScreen extends StatefulWidget {
const StudentProfileScreen({super.key});

@override
State<StudentProfileScreen> createState() =>
_StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
Map<String, dynamic> user = {};
bool isLoading = true;

static const Color purple = Color(0xFF7C3AED);
static const Color navy = Color(0xFF111827);

@override
void initState() {
super.initState();
loadProfile();
}

Future<void> loadProfile() async {
final prefs = await SharedPreferences.getInstance();
final savedUser = prefs.getString('user_data');

if (savedUser != null) {
try {
final decoded = jsonDecode(savedUser);
if (decoded is Map<String, dynamic>) {
user = decoded;
}
} catch (_) {
// Handle missing or invalid saved user data.
}
}

if (mounted) {
setState(() => isLoading = false);
}
}

Future<void> logout() async {
final confirm = await showDialog<bool>(
context: context,
builder: (context) => AlertDialog(
title: const Text('Log out?'),
content: const Text(
'Are you sure you want to log out of CampusHub?',
),
actions: [
TextButton(
onPressed: () => Navigator.pop(context, false),
child: const Text('Cancel'),
),
FilledButton(
onPressed: () => Navigator.pop(context, true),
child: const Text('Log out'),
),
],
),
);

if (confirm != true || !mounted) return;

final prefs = await SharedPreferences.getInstance();

await prefs.remove('auth_token');
await prefs.remove('user_data');

if (!mounted) return;

Navigator.of(context).pushNamedAndRemoveUntil(
'/login',
(route) => false,
);
}

Widget profileItem(
IconData icon,
String title,
String value,
) {
return Card(
elevation: 0,
color: Colors.white,
margin: const EdgeInsets.only(bottom: 12),
child: ListTile(
leading: CircleAvatar(
backgroundColor: purple.withValues(alpha: 0.10),
child: Icon(icon, color: purple),
),
title: Text(
title,
style: const TextStyle(
color: Colors.black54,
fontSize: 13,
),
),
subtitle: Padding(
padding: const EdgeInsets.only(top: 4),
child: Text(
value.isEmpty ? 'Not provided' : value,
style: const TextStyle(
color: navy,
fontWeight: FontWeight.w600,
fontSize: 15,
),
),
),
),
);
}

@override
Widget build(BuildContext context) {
final name = user['full_name']?.toString() ?? 'Student';
final email = user['email']?.toString() ?? '';
final studentId = user['user_id']?.toString() ?? '';
final university = user['university']?.toString() ?? '';
final course = user['course']?.toString() ?? '';
final semester = user['semester']?.toString() ?? '';

return Scaffold(
backgroundColor: const Color(0xFFF6F4FF),
appBar: AppBar(
title: const Text('My Profile'),
backgroundColor: navy,
foregroundColor: Colors.white,
),
body: isLoading
? const Center(child: CircularProgressIndicator())
    : ListView(
padding: const EdgeInsets.all(20),
children: [
Container(
padding: const EdgeInsets.all(24),
decoration: BoxDecoration(
color: navy,
borderRadius: BorderRadius.circular(20),
),
child: Column(
children: [
CircleAvatar(
radius: 42,
backgroundColor: purple,
child: Text(
name.trim().isEmpty
? 'S'
    : name.trim()[0].toUpperCase(),
style: const TextStyle(
color: Colors.white,
fontSize: 32,
fontWeight: FontWeight.bold,
),
),
),
const SizedBox(height: 14),
Text(
name,
textAlign: TextAlign.center,
style: const TextStyle(
color: Colors.white,
fontSize: 23,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 6),
const Text(
'CampusHub Student',
style: TextStyle(color: Colors.white70),
),
],
),
),
const SizedBox(height: 24),
const Text(
'Personal and academic information',
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
color: navy,
),
),
const SizedBox(height: 14),
profileItem(Icons.badge_outlined, 'Student ID', studentId),
profileItem(Icons.email_outlined, 'Email', email),
profileItem(
Icons.account_balance_outlined,
'University',
university,
),
profileItem(Icons.school_outlined, 'Course', course),
profileItem(
Icons.menu_book_outlined,
'Semester',
semester,
),
const SizedBox(height: 20),
SizedBox(
height: 50,
child: FilledButton.icon(
onPressed: logout,
icon: const Icon(Icons.logout),
label: const Text('Log out'),
style: FilledButton.styleFrom(
backgroundColor: Colors.red.shade700,
),
),
),
],
),
);
}
}