import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/resume_model.dart';

class SavedResumeModel {
  final String id;
  final String templateId;
  final ResumeModel resumeData;
  final DateTime createdAt;

  SavedResumeModel({
    required this.id,
    required this.templateId,
    required this.resumeData,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'templateId': templateId,
      'resumeData': resumeData.toMap(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SavedResumeModel.fromMap(Map<String, dynamic> map) {
    return SavedResumeModel(
      id: map['id'] ?? '',
      templateId: map['templateId'] ?? '',
      resumeData: ResumeModel.fromMap(Map<String, dynamic>.from(map['resumeData'] ?? {})),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class LocalStorage {
  static const String _keySavedResumes = 'saved_resumes';
  static const String _keyDownloadCount = 'download_count';
  static const String _keyProfileName = 'profile_name';
  static const String _keyProfileEmail = 'profile_email';
  static const String _keyProfileCountry = 'profile_country';
  static const String _keyProfilePicPath = 'profile_pic_path';
  static const String _keySeenProfileSetup = 'seen_profile_setup';

  // Save profile details
  static Future<void> saveProfile({
    required String name,
    required String email,
    required String country,
    required String picPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProfileName, name);
    await prefs.setString(_keyProfileEmail, email);
    await prefs.setString(_keyProfileCountry, country);
    await prefs.setString(_keyProfilePicPath, picPath);
  }

  // Get profile details
  static Future<Map<String, String>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyProfileName) ?? '',
      'email': prefs.getString(_keyProfileEmail) ?? '',
      'country': prefs.getString(_keyProfileCountry) ?? '',
      'picPath': prefs.getString(_keyProfilePicPath) ?? '',
    };
  }

  // Set whether user has completed or skipped profile setup
  static Future<void> setSeenProfileSetup(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySeenProfileSetup, value);
  }

  // Check if user has seen/completed profile setup
  static Future<bool> hasSeenProfileSetup() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySeenProfileSetup) ?? false;
  }

  // Get all saved resumes
  static Future<List<SavedResumeModel>> getResumes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_keySavedResumes);
    if (jsonStr == null || jsonStr.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> decoded = json.decode(jsonStr);
      return decoded.map((item) => SavedResumeModel.fromMap(Map<String, dynamic>.from(item))).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // latest first
    } catch (e) {
      return [];
    }
  }

  // Save a new or update an existing resume
  static Future<void> saveResume(ResumeModel resumeData, String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getResumes();
    
    // Check if we already have a resume with the same details or just append it
    final String uniqueId = DateTime.now().millisecondsSinceEpoch.toString();
    final newResume = SavedResumeModel(
      id: uniqueId,
      templateId: templateId,
      resumeData: resumeData,
      createdAt: DateTime.now(),
    );

    list.add(newResume);

    final String encoded = json.encode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_keySavedResumes, encoded);
  }

  // Delete a resume
  static Future<void> deleteResume(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getResumes();
    list.removeWhere((item) => item.id == id);
    
    final String encoded = json.encode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_keySavedResumes, encoded);
  }

  // Increment download count
  static Future<void> incrementDownloadCount() async {
    final prefs = await SharedPreferences.getInstance();
    final int current = prefs.getInt(_keyDownloadCount) ?? 0;
    await prefs.setInt(_keyDownloadCount, current + 1);
  }

  // Get download count
  static Future<int> getDownloadCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyDownloadCount) ?? 0;
  }

  // Clear all data
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySavedResumes);
    await prefs.remove(_keyDownloadCount);
    await prefs.remove(_keyProfileName);
    await prefs.remove(_keyProfileEmail);
    await prefs.remove(_keyProfileCountry);
    await prefs.remove(_keyProfilePicPath);
    await prefs.remove(_keySeenProfileSetup);
  }
}
