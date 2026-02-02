import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class JDUploadScreen extends StatefulWidget {
  const JDUploadScreen({super.key});

  @override
  State<JDUploadScreen> createState() => _JDUploadScreenState();
}

class _JDUploadScreenState extends State<JDUploadScreen> {
  final _jdController = TextEditingController();
  String? _fileName;
  String? _filePath;
  bool _isLoading = false;

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'pdf', 'docx'],
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _fileName = result.files.single.name;
        _filePath = result.files.single.path;
      });
    }
  }

  Future<void> _submitJD() async {
    if ((_jdController.text.trim().isEmpty) && _filePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please paste a JD or upload a file"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    http.Response response;
    if (_filePath != null) {
      // Upload file to backend
      final request = http.MultipartRequest(
        'POST',
        Uri.parse("http://10.0.2.2:8000/jd/upload"),
      );
      request.files.add(await http.MultipartFile.fromPath('file', _filePath!));
      final streamed = await request.send();
      response = await http.Response.fromStream(streamed);
    } else {
      // Send pasted JD text
      response = await http.post(
        Uri.parse("http://10.0.2.2:8000/jd/analyze"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"jd": _jdController.text.trim()}),
      );
    }

    setState(() => _isLoading = false);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      final matched = (result['matchedRoles'] as List?)?.join(', ') ?? 'None';
      final score = result['score'] ?? 'N/A';

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("JD Analysis"),
          content: Text("Matched Roles: $matched\nScore: $score"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to analyze JD"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Job Description")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.upload_file),
                title: const Text("Upload JD File"),
                subtitle: _fileName != null ? Text("Selected: $_fileName") : null,
                onTap: _pickFile,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _jdController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: "Paste Job Description",
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _submitJD,
                icon: _isLoading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.send),
                label: Text(_isLoading ? "Analyzing..." : "Submit JD"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}