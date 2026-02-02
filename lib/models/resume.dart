class Resume {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? education;
  final String? experience;
  final String? skills;
  final String? projects;
  final String? certifications;
  final String? achievements;
  final String? extracurricular;
  final String? summary; // Career Objective

  Resume({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.education,
    this.experience,
    this.skills,
    this.projects,
    this.certifications,
    this.achievements,
    this.extracurricular,
    this.summary,
  });

  factory Resume.fromJson(Map<String, dynamic> json) {
    return Resume(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      education: json['education'],
      experience: json['experience'],
      skills: json['skills'],
      projects: json['projects'],
      certifications: json['certifications'],
      achievements: json['achievements'],
      extracurricular: json['extracurricular'],
      summary: json['summary'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'education': education,
      'experience': experience,
      'skills': skills,
      'projects': projects,
      'certifications': certifications,
      'achievements': achievements,
      'extracurricular': extracurricular,
      'summary': summary,
    };
  }
}