import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:resume_builder_app/screens/preview_screen.dart';

class ResumeFormScreen extends StatefulWidget {
  final String token;
  const ResumeFormScreen({super.key, required this.token});

  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _summaryController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _educationController = TextEditingController();
  final _experienceController = TextEditingController();
  final _skillsController = TextEditingController();
  final _projectsController = TextEditingController();
  final _certificationsController = TextEditingController();
  final _achievementsController = TextEditingController();
  final _extracurricularController = TextEditingController();

  // Lists
  final List<String> _skills = [];
  final List<String> _projects = [];
  final List<String> _certifications = [];
  final List<String> _achievements = [];
  final List<String> _extracurricular = [];

  void _submitResume() async {
    if (!_formKey.currentState!.validate()) {
      return; // stop if validation fails
    }

    final resumeData = {
      "summary": _summaryController.text.trim(),
      "name": _nameController.text.trim(),
      "email": _emailController.text.trim(),
      "phone": _phoneController.text.trim(),
      "education": _educationController.text.trim(),
      "experience": _experienceController.text.trim(),
      "skills": _skills.join(", "),
      "projects": _projects.join(", "),
      "certifications": _certifications.join(", "),
      "achievements": _achievements.join(", "),
      "extracurricular": _extracurricular.join(", "),
    };

    final response = await http.post(
      Uri.parse("http://10.0.2.2:8000/resume/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(resumeData),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      final resumeId = result['id'] ?? 'N/A';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Resume submitted! ID: $resumeId"), backgroundColor: Colors.green),
      );

      setState(() {
        _summaryController.clear();
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _educationController.clear();
        _experienceController.clear();
        _skills.clear();
        _projects.clear();
        _certifications.clear();
        _achievements.clear();
        _extracurricular.clear();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewScreen(resumeId: resumeId, token: widget.token),
        ),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to submit resume"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Resume Form")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Career Objective
            Text("Career Objective", style: Theme.of(context).textTheme.titleLarge),
            TextFormField(
              controller: _summaryController,
              decoration: const InputDecoration(labelText: "Career Objective"),
            ),
            const SizedBox(height: 16),

            // Header
            Text("Header", style: Theme.of(context).textTheme.titleLarge),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Full Name"),
              validator: (value) => value == null || value.isEmpty ? "Name is required" : null,
            ),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
              validator: (value) {
                if (value == null || value.isEmpty) return "Email is required";
                final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                return emailRegex.hasMatch(value) ? null : "Enter a valid email";
              },
            ),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: "Phone"),
              validator: (value) => value == null || value.isEmpty ? "Phone is required" : null,
            ),
            const SizedBox(height: 16),

            // Education & Experience
            Text("Education & Experience", style: Theme.of(context).textTheme.titleLarge),
            TextFormField(controller: _educationController, decoration: const InputDecoration(labelText: "Education")),
            TextFormField(controller: _experienceController, decoration: const InputDecoration(labelText: "Experience")),
            const SizedBox(height: 16),

            // Skills
            Text("Skills", style: Theme.of(context).textTheme.titleLarge),
            _buildChipSection("Skill", _skillsController, _skills),
            const SizedBox(height: 16),

            // Projects
            Text("Projects", style: Theme.of(context).textTheme.titleLarge),
            _buildChipSection("Project", _projectsController, _projects),
            const SizedBox(height: 16),

            // Certifications, Achievements, Extracurricular
            Text("Certifications, Achievements, Extracurricular", style: Theme.of(context).textTheme.titleLarge),
            _buildChipSection("Certification", _certificationsController, _certifications),
            _buildChipSection("Achievement", _achievementsController, _achievements),
            _buildChipSection("Extracurricular", _extracurricularController, _extracurricular),
            const SizedBox(height: 24),

            // Submit Button
            Center(
              child: ElevatedButton.icon(
                onPressed: _submitResume,
                icon: const Icon(Icons.send),
                label: const Text("Submit Resume"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipSection(String label, TextEditingController controller, List<String> list) {
    return StatefulBuilder(
      builder: (context, setChipState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Add $label",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_circle),
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      setChipState(() {
                        list.add(controller.text.trim());
                        controller.clear();
                      });
                    }
                  },
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              children: list.map((item) {
                return Chip(
                  label: Text(item),
                  deleteIcon: const Icon(Icons.close),
                  onDeleted: () {
                    setChipState(() {
                      list.remove(item);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}