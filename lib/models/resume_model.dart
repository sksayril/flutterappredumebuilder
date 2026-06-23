class PersonalInfo {
  String name;
  String email;
  String phone;
  String address;
  String profession;
  String bio;
  String? avatarPath;

  PersonalInfo({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.profession,
    required this.bio,
    this.avatarPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'profession': profession,
      'bio': bio,
      'avatarPath': avatarPath,
    };
  }

  factory PersonalInfo.fromMap(Map<String, dynamic> map) {
    return PersonalInfo(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      profession: map['profession'] ?? '',
      bio: map['bio'] ?? '',
      avatarPath: map['avatarPath'],
    );
  }
}

class ExperienceItem {
  String jobTitle;
  String company;
  String duration;
  String description;

  ExperienceItem({
    required this.jobTitle,
    required this.company,
    required this.duration,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'jobTitle': jobTitle,
      'company': company,
      'duration': duration,
      'description': description,
    };
  }

  factory ExperienceItem.fromMap(Map<String, dynamic> map) {
    return ExperienceItem(
      jobTitle: map['jobTitle'] ?? '',
      company: map['company'] ?? '',
      duration: map['duration'] ?? '',
      description: map['description'] ?? '',
    );
  }
}

class EducationItem {
  String degree;
  String school;
  String duration;

  EducationItem({
    required this.degree,
    required this.school,
    required this.duration,
  });

  Map<String, dynamic> toMap() {
    return {
      'degree': degree,
      'school': school,
      'duration': duration,
    };
  }

  factory EducationItem.fromMap(Map<String, dynamic> map) {
    return EducationItem(
      degree: map['degree'] ?? '',
      school: map['school'] ?? '',
      duration: map['duration'] ?? '',
    );
  }
}

class ResumeModel {
  PersonalInfo personalInfo;
  List<ExperienceItem> experience;
  List<EducationItem> education;
  List<String> skills;

  ResumeModel({
    required this.personalInfo,
    required this.experience,
    required this.education,
    required this.skills,
  });

  Map<String, dynamic> toMap() {
    return {
      'personalInfo': personalInfo.toMap(),
      'experience': experience.map((x) => x.toMap()).toList(),
      'education': education.map((x) => x.toMap()).toList(),
      'skills': skills,
    };
  }

  factory ResumeModel.fromMap(Map<String, dynamic> map) {
    return ResumeModel(
      personalInfo: PersonalInfo.fromMap(Map<String, dynamic>.from(map['personalInfo'] ?? {})),
      experience: List<ExperienceItem>.from((map['experience'] ?? []).map((x) => ExperienceItem.fromMap(Map<String, dynamic>.from(x)))),
      education: List<EducationItem>.from((map['education'] ?? []).map((x) => EducationItem.fromMap(Map<String, dynamic>.from(x)))),
      skills: List<String>.from(map['skills'] ?? []),
    );
  }
}
