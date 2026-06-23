import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../models/template_model.dart';
import '../../models/resume_model.dart';
import '../../core/utils/pdf_generator.dart';
import '../../core/utils/local_storage.dart';

class ResumePreviewScreen extends StatelessWidget {
  final TemplateModel template;
  final ResumeModel resume;

  const ResumePreviewScreen({
    Key? key,
    required this.template,
    required this.resume,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Resume Preview",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.white,
        elevation: 0.5,
        foregroundColor: AppColors.textDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              LocalStorage.incrementDownloadCount();
              PdfGenerator.generateAndPrint(template, resume);
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Realistic sheet container resembling A4 paper
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: AspectRatio(
                aspectRatio: 0.707, // A4 ratio
                child: template.hasLeftSidebar 
                    ? _buildSidebarLayout(context) 
                    : _buildCleanLayout(context),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Your resume is ready!",
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 6),
            Text(
              "Click the button below to download your professional PDF document.",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                LocalStorage.incrementDownloadCount();
                PdfGenerator.generateAndPrint(template, resume);
              },
              icon: const Icon(Icons.download_rounded, color: Colors.white),
              label: Text("Download PDF", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // TWO COLUMN SIDEBAR LAYOUT
  Widget _buildSidebarLayout(BuildContext context) {
    final bool isDarkSidebar = template.darkBlockColor != null;
    final Color sideBg = isDarkSidebar ? template.darkBlockColor! : template.sidebarColor;
    final Color sideTextColor = Colors.white;
    final Color sideTextColorMuted = Colors.white.withOpacity(0.7);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sidebar (35% width)
        Expanded(
          flex: 35,
          child: Container(
            color: sideBg,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Avatar Placeholder
                Center(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: resume.personalInfo.avatarPath != null
                        ? Image.file(
                            File(resume.personalInfo.avatarPath!),
                            fit: BoxFit.cover,
                          )
                        : Center(
                            child: Text(
                              resume.personalInfo.name.isNotEmpty 
                                  ? resume.personalInfo.name[0].toUpperCase() 
                                  : 'U',
                              style: GoogleFonts.outfit(
                                fontSize: 18, 
                                fontWeight: FontWeight.bold,
                                color: sideTextColor,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Contact Details
                _buildHeaderLine("CONTACT", sideTextColor),
                const SizedBox(height: 6),
                _buildContactText(resume.personalInfo.email, sideTextColorMuted),
                _buildContactText(resume.personalInfo.phone, sideTextColorMuted),
                _buildContactText(resume.personalInfo.address, sideTextColorMuted),
                const SizedBox(height: 16),

                // Education Details
                _buildHeaderLine("EDUCATION", sideTextColor),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: resume.education.length,
                    itemBuilder: (context, idx) {
                      final edu = resume.education[idx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              edu.degree,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(fontSize: 8.5, fontWeight: FontWeight.bold, color: sideTextColor),
                            ),
                            Text(
                              edu.school,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(fontSize: 7.5, color: sideTextColorMuted),
                            ),
                            Text(
                              edu.duration,
                              style: GoogleFonts.outfit(fontSize: 6.5, color: sideTextColorMuted),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Skills List
                _buildHeaderLine("SKILLS", sideTextColor),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: resume.skills.length,
                    itemBuilder: (context, idx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          "• ${resume.skills[idx]}",
                          style: GoogleFonts.outfit(fontSize: 8, color: sideTextColorMuted),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        // Main Body (65% width)
        Expanded(
          flex: 65,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Name & Profession)
                Text(
                  resume.personalInfo.name.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  resume.personalInfo.profession.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: template.sidebarColor,
                  ),
                ),
                const SizedBox(height: 12),

                // About Me
                _buildHeaderLine("ABOUT ME", AppColors.textDark, dividerColor: template.sidebarColor),
                const SizedBox(height: 4),
                Text(
                  resume.personalInfo.bio,
                  style: GoogleFonts.outfit(
                    fontSize: 8,
                    height: 1.3,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),

                // Experience
                _buildHeaderLine("EXPERIENCE", AppColors.textDark, dividerColor: template.sidebarColor),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: resume.experience.length,
                    itemBuilder: (context, idx) {
                      final exp = resume.experience[idx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  exp.jobTitle,
                                  style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                ),
                                Text(
                                  exp.duration,
                                  style: GoogleFonts.outfit(fontSize: 7.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 1),
                            Text(
                              exp.company,
                              style: GoogleFonts.outfit(fontSize: 8, fontWeight: FontWeight.bold, color: template.sidebarColor),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              exp.description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(fontSize: 7.5, height: 1.2, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // SINGLE COLUMN / CLEAN LAYOUT
  Widget _buildCleanLayout(BuildContext context) {
    final Color accentColor = template.sidebarColor;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header Area
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (resume.personalInfo.avatarPath != null) ...[
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.file(
                    File(resume.personalInfo.avatarPath!),
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resume.personalInfo.name.toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      resume.personalInfo.profession.toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(resume.personalInfo.email, style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textMuted)),
                  Text(resume.personalInfo.phone, style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textMuted)),
                  Text(resume.personalInfo.address, style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: accentColor, thickness: 1),
          const SizedBox(height: 8),

          // About Section
          _buildHeaderLine("ABOUT ME", AppColors.textDark, dividerColor: accentColor),
          const SizedBox(height: 4),
          Text(
            resume.personalInfo.bio,
            style: GoogleFonts.outfit(
              fontSize: 8,
              height: 1.3,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),

          // Two columns below About
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column: Experience
                Expanded(
                  flex: 65,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderLine("EXPERIENCE", AppColors.textDark, dividerColor: accentColor),
                      const SizedBox(height: 6),
                      Expanded(
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: resume.experience.length,
                          itemBuilder: (context, idx) {
                            final exp = resume.experience[idx];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        exp.jobTitle,
                                        style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                      ),
                                      Text(
                                        exp.duration,
                                        style: GoogleFonts.outfit(fontSize: 7, color: AppColors.textMuted),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    exp.company,
                                    style: GoogleFonts.outfit(fontSize: 7.5, fontWeight: FontWeight.bold, color: accentColor),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    exp.description,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(fontSize: 7.5, height: 1.2, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Right column: Education & Skills
                Expanded(
                  flex: 35,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Education
                      _buildHeaderLine("EDUCATION", AppColors.textDark, dividerColor: accentColor),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: resume.education.length,
                          itemBuilder: (context, idx) {
                            final edu = resume.education[idx];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    edu.degree,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                  ),
                                  Text(
                                    edu.school,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.outfit(fontSize: 7, color: AppColors.textMuted),
                                  ),
                                  Text(
                                    edu.duration,
                                    style: GoogleFonts.outfit(fontSize: 6, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Skills
                      _buildHeaderLine("SKILLS", AppColors.textDark, dividerColor: accentColor),
                      const SizedBox(height: 6),
                      Expanded(
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: resume.skills.length,
                          itemBuilder: (context, idx) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                "• ${resume.skills[idx]}",
                                style: GoogleFonts.outfit(fontSize: 8, color: AppColors.textMuted),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderLine(String text, Color color, {Color? dividerColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: GoogleFonts.outfit(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 1),
        Container(
          width: 15,
          height: 1,
          color: dividerColor ?? color.withOpacity(0.4),
        ),
      ],
    );
  }

  Widget _buildContactText(String text, Color color) {
    if (text.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.outfit(fontSize: 7.5, color: color),
      ),
    );
  }
}
