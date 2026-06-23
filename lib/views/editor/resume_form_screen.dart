import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../models/template_model.dart';
import '../../models/resume_model.dart';
import '../preview/resume_preview_screen.dart';
import '../../core/utils/local_storage.dart';

class ResumeFormScreen extends StatefulWidget {
  final TemplateModel template;
  final ResumeModel? prefilledResume;

  const ResumeFormScreen({
    Key? key,
    required this.template,
    this.prefilledResume,
  }) : super(key: key);

  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen> {
  int _currentStep = 0;
  String? _selectedImagePath;

  // Form keys
  final _personalFormKey = GlobalKey<FormState>();

  // Step 1: Personal Info Controllers
  late TextEditingController _nameController;
  late TextEditingController _professionController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _bioController;

  // Step 2: Experience & Education Lists
  List<ExperienceItem> _experienceList = [];
  List<EducationItem> _educationList = [];

  // Step 3: Skills Controller
  late TextEditingController _skillsController;

  @override
  void initState() {
    super.initState();
    _initializeMockData();
  }

  void _initializeMockData() {
    final prefilled = widget.prefilledResume;

    if (prefilled != null) {
      _nameController = TextEditingController(text: prefilled.personalInfo.name);
      _professionController = TextEditingController(text: prefilled.personalInfo.profession);
      _emailController = TextEditingController(text: prefilled.personalInfo.email);
      _phoneController = TextEditingController(text: prefilled.personalInfo.phone);
      _addressController = TextEditingController(text: prefilled.personalInfo.address);
      _bioController = TextEditingController(text: prefilled.personalInfo.bio);
      _selectedImagePath = prefilled.personalInfo.avatarPath;
      _experienceList = List<ExperienceItem>.from(prefilled.experience);
      _educationList = List<EducationItem>.from(prefilled.education);
      _skillsController = TextEditingController(text: prefilled.skills.join(', '));
      return;
    }

    // Start with empty details so the user can enter their own data from scratch
    _nameController = TextEditingController(text: '');
    _professionController = TextEditingController(text: '');
    _emailController = TextEditingController(text: '');
    _phoneController = TextEditingController(text: '');
    _addressController = TextEditingController(text: '');
    _bioController = TextEditingController(text: '');
    _selectedImagePath = null;
    _experienceList = [];
    _educationList = [];
    _skillsController = TextEditingController(text: '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _professionController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  // Add items dynamically
  void _addExperience() {
    setState(() {
      _experienceList.add(ExperienceItem(jobTitle: '', company: '', duration: '', description: ''));
    });
  }

  void _addEducation() {
    setState(() {
      _educationList.add(EducationItem(degree: '', school: '', duration: ''));
    });
  }

  void _removeExperience(int index) {
    setState(() {
      _experienceList.removeAt(index);
    });
  }

  void _removeEducation(int index) {
    setState(() {
      _educationList.removeAt(index);
    });
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_personalFormKey.currentState!.validate()) {
        setState(() {
          _currentStep++;
        });
      }
    } else if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      _generateResume();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _generateResume() {
    // Parse skills
    final List<String> skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final resumeData = ResumeModel(
      personalInfo: PersonalInfo(
        name: _nameController.text,
        profession: _professionController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        bio: _bioController.text,
        avatarPath: _selectedImagePath,
      ),
      experience: _experienceList,
      education: _educationList,
      skills: skills,
    );

    // Save generated resume to local storage history
    LocalStorage.saveResume(resumeData, widget.template.id);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResumePreviewScreen(
          template: widget.template,
          resume: resumeData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Create Resume - ${widget.template.name}",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.white,
        elevation: 0.5,
        foregroundColor: AppColors.textDark,
      ),
      body: Column(
        children: [
          _buildProgressStepper(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: _buildStepContent(),
            ),
          ),
          _buildBottomNavigationBar(),
        ],
      ),
    );
  }

  Widget _buildProgressStepper() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStepIndicator(0, "Personal", Icons.person_rounded),
          _buildStepDivider(),
          _buildStepIndicator(1, "Work & Edu", Icons.work_rounded),
          _buildStepDivider(),
          _buildStepIndicator(2, "Skills", Icons.psychology_rounded),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(int stepIndex, String title, IconData icon) {
    final bool isActive = _currentStep == stepIndex;
    final bool isCompleted = _currentStep > stepIndex;

    Color stepColor = isCompleted
        ? AppColors.accentGreen
        : isActive
            ? AppColors.primary
            : AppColors.textMuted.withOpacity(0.4);

    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryLight : AppColors.background,
            shape: BoxShape.circle,
            border: Border.all(color: stepColor, width: 2),
          ),
          child: Icon(
            isCompleted ? Icons.check_circle_rounded : icon,
            color: stepColor,
            size: 18,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? AppColors.textDark : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider() {
    return Container(
      width: 40,
      height: 2,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildPersonalInfoForm();
      case 1:
        return _buildWorkAndEduForm();
      case 2:
        return _buildSkillsForm();
      default:
        return Container();
    }
  }

  Widget _buildPersonalInfoForm() {
    return Form(
      key: _personalFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("Personal Details", "Fill in your core contact information"),
          const SizedBox(height: 20),
          Center(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _pickProfileImage,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _selectedImagePath != null
                        ? Image.file(
                            File(_selectedImagePath!),
                            fit: BoxFit.cover,
                          )
                        : Icon(
                            Icons.add_a_photo_outlined,
                            color: AppColors.primary,
                            size: 28,
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _pickProfileImage,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildTextField("Full Name", _nameController, Icons.person_outline, true),
          const SizedBox(height: 16),
          _buildTextField("Professional Title", _professionController, Icons.badge_outlined, true),
          const SizedBox(height: 16),
          _buildTextField("Email Address", _emailController, Icons.email_outlined, true, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          _buildTextField("Phone Number", _phoneController, Icons.phone_android_outlined, true, keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          _buildTextField("Location / Address", _addressController, Icons.location_on_outlined, true),
          const SizedBox(height: 16),
          _buildTextField("Professional Summary (Bio)", _bioController, Icons.description_outlined, true, maxLines: 4),
        ],
      ),
    );
  }

  Widget _buildWorkAndEduForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader("Work Experience", "Tell us about your career path"),
            TextButton.icon(
              onPressed: _addExperience,
              icon: const Icon(Icons.add, size: 16),
              label: Text("Add", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_experienceList.isEmpty)
          _buildEmptyFormPlaceholder("No work experience added yet. Tap Add to add.")
        else
          ...List.generate(_experienceList.length, (index) => _buildExperienceCard(index)),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader("Education", "Enter your degrees & credentials"),
            TextButton.icon(
              onPressed: _addEducation,
              icon: const Icon(Icons.add, size: 16),
              label: Text("Add", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_educationList.isEmpty)
          _buildEmptyFormPlaceholder("No education items added yet. Tap Add to add.")
        else
          ...List.generate(_educationList.length, (index) => _buildEducationCard(index)),
      ],
    );
  }

  Widget _buildSkillsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Skills & Expertise", "Add comma-separated skills to build your expertise section"),
        const SizedBox(height: 16),
        _buildTextField(
          "Enter Skills (comma-separated)",
          _skillsController,
          Icons.psychology_outlined,
          true,
          maxLines: 3,
          hint: "e.g. Flutter, Dart, Java, UI/UX Design, Leadership",
        ),
        const SizedBox(height: 24),
        _buildSectionHeader("Template Layout Selected", "Review your choice"),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: widget.template.sidebarColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.style_outlined, color: widget.template.sidebarColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.template.name,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.template.hasLeftSidebar ? "Two-column sidebar layout" : "Single-column clean layout",
                      style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    bool required, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return "This field is required";
          }
          return null;
        },
        style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textDark),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 13),
          prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildEmptyFormPlaceholder(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid),
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
        ),
      ),
    );
  }

  Widget _buildExperienceCard(int index) {
    final exp = _experienceList[index];

    return Container(
      key: ObjectKey(exp),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Experience #${index + 1}",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark),
              ),
              IconButton(
                onPressed: () => _removeExperience(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: exp.jobTitle,
            onChanged: (val) => exp.jobTitle = val,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Job Title", isDense: true),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: exp.company,
            onChanged: (val) => exp.company = val,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Company", isDense: true),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: exp.duration,
            onChanged: (val) => exp.duration = val,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Duration / Period", isDense: true),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: exp.description,
            onChanged: (val) => exp.description = val,
            maxLines: 2,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Description / Roles", isDense: true),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationCard(int index) {
    final edu = _educationList[index];

    return Container(
      key: ObjectKey(edu),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Education #${index + 1}",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark),
              ),
              IconButton(
                onPressed: () => _removeEducation(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: edu.degree,
            onChanged: (val) => edu.degree = val,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Degree / Course", isDense: true),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: edu.school,
            onChanged: (val) => edu.school = val,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Institution / School", isDense: true),
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: edu.duration,
            onChanged: (val) => edu.duration = val,
            style: GoogleFonts.outfit(fontSize: 13),
            decoration: const InputDecoration(labelText: "Duration / Period", isDense: true),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            OutlinedButton(
              onPressed: _prevStep,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                "Back",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            )
          else
            const SizedBox(),
          ElevatedButton(
            onPressed: _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              elevation: 2,
            ),
            child: Text(
              _currentStep == 2 ? "Generate" : "Continue",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
