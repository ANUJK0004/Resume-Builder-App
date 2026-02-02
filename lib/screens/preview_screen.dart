import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class PreviewScreen extends StatefulWidget {
  final String? resumeId;   // ✅ optional now
  final String token;

  const PreviewScreen({super.key, this.resumeId, required this.token});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  List<Map<String, dynamic>> _resumes = [];
  Map<String, dynamic>? _resume;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  void _loadPreview() async {
    try {
      if (widget.resumeId != null) {
        // ✅ fetch specific resume
        final response = await http.get(
          Uri.parse("http://10.0.2.2:8000/resume/${widget.resumeId}"),
          headers: {"Authorization": "Bearer ${widget.token}"},
        );
        if (response.statusCode == 200) {
          setState(() {
            _resume = jsonDecode(response.body);
            _isLoading = false;
          });
        }
      } else {
        // ✅ fetch all resumes
        final response = await http.get(
          Uri.parse("http://10.0.2.2:8000/resume"),
          headers: {"Authorization": "Bearer ${widget.token}"},
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as List;
          setState(() {
            _resumes = data.cast<Map<String, dynamic>>();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load resume(s): $e"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _exportPdf(String resumeId) async {
    try {
      // Adjusted endpoint to match FastAPI router prefix
      final response = await http.get(
        Uri.parse("http://10.0.2.2:8000/export/pdf/$resumeId"),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final dir = await getApplicationDocumentsDirectory();
        final file = File("${dir.path}/resume_$resumeId.pdf");
        await file.writeAsBytes(bytes);

        // Try opening the file with default PDF viewer
        final result = await OpenFile.open(file.path);
        if (result.type == ResultType.done) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("PDF exported successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("PDF saved but could not be opened: ${result.message}"),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to export PDF: ${response.statusCode}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error exporting PDF: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildChipSection(String title, String? data, Color color) {
    if (data == null || data.trim().isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          spacing: 8,
          children: data
              .split(',')
              .map((item) => Chip(
            label: Text(item.trim()),
            backgroundColor: color.withOpacity(0.1),
            labelStyle: TextStyle(color: color),
          ))
              .toList(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildResumeCard(Map<String, dynamic> resume) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(resume['name'] ?? 'Unnamed'),
        subtitle: Text(resume['summary'] ?? ''),
        trailing: IconButton(
          icon: const Icon(Icons.picture_as_pdf),
          onPressed: () => _exportPdf(resume['id'].toString()),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PreviewScreen(
                resumeId: resume['id'].toString(),
                token: widget.token,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Resume Preview")),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary))
          : widget.resumeId != null
          ? _resume == null
          ? const Center(child: Text("Resume not found"))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_resume!['summary'] ?? '',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: Colors.black87,
                )),
            const SizedBox(height: 16),
            Text(_resume!['name'] ?? '',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                )),
            const SizedBox(height: 12),
            ListTile(leading: const Icon(Icons.email), title: Text(_resume!['email'] ?? '')),
            ListTile(leading: const Icon(Icons.phone), title: Text(_resume!['phone'] ?? '')),
            ListTile(leading: const Icon(Icons.school), title: Text(_resume!['education'] ?? '')),
            ListTile(leading: const Icon(Icons.work_history), title: Text(_resume!['experience'] ?? '')),
            const Divider(),
            _buildChipSection("Skills", _resume!['skills'], Colors.blue),
            _buildChipSection("Projects", _resume!['projects'], Colors.orange),
            _buildChipSection("Certifications", _resume!['certifications'], Colors.green),
            _buildChipSection("Achievements", _resume!['achievements'], Colors.purple),
            _buildChipSection("Extracurricular", _resume!['extracurricular'], Colors.red),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _exportPdf(widget.resumeId!),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("Export as PDF"),
            ),
          ],
        ),
      )
          : _resumes.isEmpty
          ? const Center(child: Text("No resumes found"))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _resumes.length,
        itemBuilder: (_, i) => _buildResumeCard(_resumes[i]),
      ),
    );
  }
}