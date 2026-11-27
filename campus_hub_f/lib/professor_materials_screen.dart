import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProfessorMaterialsScreen extends StatefulWidget {
  const ProfessorMaterialsScreen({super.key});

  @override
  State<ProfessorMaterialsScreen> createState() =>
      _ProfessorMaterialsScreenState();
}

class _ProfessorMaterialsScreenState
    extends State<ProfessorMaterialsScreen> {
  static const String uploadApi =
      'http://localhost/campushub_api/upload_material.php';

  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final descriptionController = TextEditingController();

  PlatformFile? selectedFile;
  bool isUploading = false;

  static const Color purple = Color(0xFF7C3AED);

  // Available study material categories
  static const List<String> materialCategories = [
    'Notes',
    'Previous Papers',
    'Syllabus',
    'PPTs',
    'Timetables',
    'Videos',
    'Other',
  ];

  String selectedCategory = 'Notes';

  Future<void> _chooseFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
          'txt',
        ],
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;

      if (file.size > 10 * 1024 * 1024) {
        _showMessage('File size must be 10 MB or less.');
        return;
      }

      if (file.bytes == null) {
        _showMessage(
          'Could not read this file. Please choose it again.',
        );
        return;
      }

      setState(() {
        selectedFile = file;
      });
    } catch (e) {
      _showMessage('Could not select the file: $e');
    }
  }

  Future<void> _uploadMaterial() async {
    final title = titleController.text.trim();
    final subject = subjectController.text.trim();

    if (title.isEmpty || subject.isEmpty) {
      _showMessage('Please enter the material title and subject.');
      return;
    }

    if (!materialCategories.contains(selectedCategory)) {
      _showMessage('Please select a valid material category.');
      return;
    }

    if (selectedFile == null || selectedFile!.bytes == null) {
      _showMessage('Please select a study file first.');
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Please log in again.');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(uploadApi),
      );

      request.headers['Authorization'] = 'Bearer $token';

      // Material details sent to the PHP API
      request.fields['title'] = title;
      request.fields['subject'] = subject;
      request.fields['description'] =
          descriptionController.text.trim();
      request.fields['category'] = selectedCategory;

      // Attach the selected file
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          selectedFile!.bytes!,
          filename: selectedFile!.name,
        ),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } catch (_) {
        throw Exception(
          'The server returned an invalid response. '
              'Check upload_material.php.',
        );
      }

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Upload failed. Please try again.',
        );
      }

      if (!mounted) return;

      titleController.clear();
      subjectController.clear();
      descriptionController.clear();

      setState(() {
        selectedFile = null;
        selectedCategory = 'Notes';
      });

      _showMessage('Study material uploaded successfully!');
    } catch (e) {
      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FF),
      appBar: AppBar(
        title: const Text(
          'Study Materials',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF111827),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Upload Study Material',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Share notes, syllabus, presentations and papers '
                'with students at your university.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),

          // Material title
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: 'Material Title',
              hintText: 'e.g. Unit 1 Notes',
              prefixIcon: Icon(Icons.title),
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Subject
          TextField(
            controller: subjectController,
            decoration: const InputDecoration(
              labelText: 'Subject',
              hintText: 'e.g. Database Management System',
              prefixIcon: Icon(Icons.menu_book),
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // NEW: Material category dropdown
          DropdownButtonFormField<String>(
            value: selectedCategory,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Material Category',
              prefixIcon: Icon(Icons.category_outlined),
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: materialCategories.map((category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: isUploading
                ? null
                : (value) {
              if (value != null) {
                setState(() {
                  selectedCategory = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          // Optional description
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              hintText: 'Enter details about this material',
              prefixIcon: Icon(Icons.description_outlined),
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),

          // File selection panel
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: purple.withValues(alpha: 0.4),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  size: 48,
                  color: purple,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Choose a study file',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'PDF, DOC, DOCX, PPT, PPTX or TXT\n'
                      'Maximum size: 10 MB',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: isUploading ? null : _chooseFile,
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Browse files'),
                ),
                if (selectedFile != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.insert_drive_file,
                        color: purple,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedFile!.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove selected file',
                        onPressed: isUploading
                            ? null
                            : () {
                          setState(() {
                            selectedFile = null;
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Text(
                    '${(selectedFile!.size / 1024).toStringAsFixed(1)} KB',
                    style: const TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Upload button
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: isUploading ? null : _uploadMaterial,
              icon: isUploading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.upload_file),
              label: Text(
                isUploading ? 'Uploading...' : 'Upload Material',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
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
}