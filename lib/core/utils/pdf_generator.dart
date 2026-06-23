import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/template_model.dart';
import '../../models/resume_model.dart';

class PdfGenerator {
  static Future<void> generateAndPrint(TemplateModel template, ResumeModel resume) async {
    final pdf = pw.Document();

    // Convert Flutter colors to PDF colors
    final sidebarPdfColor = PdfColor.fromInt(template.sidebarColor.value);
    final darkBlockPdfColor = template.darkBlockColor != null 
        ? PdfColor.fromInt(template.darkBlockColor!.value) 
        : null;

    final themeColor = sidebarPdfColor;

    // Load fonts
    final fontRegular = await PdfGoogleFonts.outfitRegular();
    final fontBold = await PdfGoogleFonts.outfitBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          if (template.hasLeftSidebar) {
            // Sidebar Layout (Two columns)
            final sideColor = darkBlockPdfColor ?? sidebarPdfColor;
            final isDarkSidebar = template.darkBlockColor != null;
            final textSideColor = isDarkSidebar ? PdfColors.white : PdfColors.white;
            final textSideColorMuted = isDarkSidebar ? PdfColors.grey300 : PdfColors.grey200;

            return pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Left Sidebar (35% width)
                pw.Expanded(
                  flex: 35,
                  child: pw.Container(
                    color: sideColor,
                    padding: const pw.EdgeInsets.all(20),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // Profile photo placeholder / user uploaded photo
                        pw.Container(
                          width: 50,
                          height: 50,
                          decoration: const pw.BoxDecoration(
                            color: PdfColors.white,
                            shape: pw.BoxShape.circle,
                          ),
                          child: resume.personalInfo.avatarPath != null
                              ? pw.ClipOval(
                                  child: pw.Image(
                                    pw.MemoryImage(
                                      File(resume.personalInfo.avatarPath!).readAsBytesSync(),
                                    ),
                                    fit: pw.BoxFit.cover,
                                  ),
                                )
                              : pw.Center(
                                  child: pw.Text(
                                    resume.personalInfo.name.isNotEmpty 
                                        ? resume.personalInfo.name[0].toUpperCase() 
                                        : 'U',
                                    style: pw.TextStyle(
                                      font: fontBold,
                                      fontSize: 20, 
                                      color: themeColor,
                                    ),
                                  ),
                                ),
                        ),
                        pw.SizedBox(height: 20),
                        
                        // Contact Title
                        _buildPdfHeaderLine("CONTACT", textSideColor, fontBold),
                        pw.SizedBox(height: 8),
                        _buildPdfContactText(resume.personalInfo.email, textSideColorMuted, fontRegular),
                        _buildPdfContactText(resume.personalInfo.phone, textSideColorMuted, fontRegular),
                        _buildPdfContactText(resume.personalInfo.address, textSideColorMuted, fontRegular),
                        pw.SizedBox(height: 20),

                        // Education Title
                        _buildPdfHeaderLine("EDUCATION", textSideColor, fontBold),
                        pw.SizedBox(height: 8),
                        ...resume.education.map((edu) {
                          return pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 10),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(edu.degree, style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: textSideColor)),
                                pw.Text(edu.school, style: pw.TextStyle(font: fontRegular, fontSize: 7.5, color: textSideColorMuted)),
                                pw.Text(edu.duration, style: pw.TextStyle(font: fontRegular, fontSize: 7, color: textSideColorMuted)),
                              ],
                            ),
                          );
                        }),
                        pw.SizedBox(height: 20),

                        // Skills Title
                        _buildPdfHeaderLine("SKILLS", textSideColor, fontBold),
                        pw.SizedBox(height: 8),
                        ...resume.skills.map((skill) {
                          return pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 4),
                            child: pw.Text("• $skill", style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: textSideColorMuted)),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                // Right Main Area (65% width)
                pw.Expanded(
                  flex: 65,
                  child: pw.Container(
                    color: PdfColors.white,
                    padding: const pw.EdgeInsets.all(24),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // Name & Title
                        pw.Text(
                          resume.personalInfo.name.toUpperCase(),
                          style: pw.TextStyle(font: fontBold, fontSize: 20, color: PdfColor.fromInt(0xFF0F172A)),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          resume.personalInfo.profession.toUpperCase(),
                          style: pw.TextStyle(font: fontBold, fontSize: 10, color: themeColor),
                        ),
                        pw.SizedBox(height: 15),

                        // About Me
                        _buildPdfHeaderLine("ABOUT ME", PdfColor.fromInt(0xFF0F172A), fontBold, dividerColor: themeColor),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          resume.personalInfo.bio,
                          style: pw.TextStyle(font: fontRegular, fontSize: 9.5, color: PdfColor.fromInt(0xFF334155)),
                        ),
                        pw.SizedBox(height: 20),

                        // Experience
                        _buildPdfHeaderLine("EXPERIENCE", PdfColor.fromInt(0xFF0F172A), fontBold, dividerColor: themeColor),
                        pw.SizedBox(height: 10),
                        ...resume.experience.map((exp) {
                          return pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 12),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Row(
                                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                  children: [
                                    pw.Text(exp.jobTitle, style: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColor.fromInt(0xFF0F172A))),
                                    pw.Text(exp.duration, style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColor.fromInt(0xFF64748B))),
                                  ],
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(exp.company, style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: themeColor)),
                                pw.SizedBox(height: 4),
                                pw.Text(exp.description, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColor.fromInt(0xFF334155))),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else {
            // Top Header Layout (Clean ATS Friendly)
            return pw.Container(
              color: PdfColors.white,
              padding: const pw.EdgeInsets.all(32),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Top Header Info
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (resume.personalInfo.avatarPath != null) ...[
                        pw.Container(
                          width: 44,
                          height: 44,
                          decoration: const pw.BoxDecoration(
                            color: PdfColors.grey300,
                            shape: pw.BoxShape.circle,
                          ),
                          child: pw.ClipOval(
                            child: pw.Image(
                              pw.MemoryImage(
                                File(resume.personalInfo.avatarPath!).readAsBytesSync(),
                              ),
                              fit: pw.BoxFit.cover,
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 10),
                      ],
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              resume.personalInfo.name.toUpperCase(),
                              style: pw.TextStyle(font: fontBold, fontSize: 22, color: PdfColor.fromInt(0xFF0F172A)),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              resume.personalInfo.profession.toUpperCase(),
                              style: pw.TextStyle(font: fontBold, fontSize: 10, color: themeColor),
                            ),
                          ],
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(resume.personalInfo.email, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColor.fromInt(0xFF334155))),
                          pw.Text(resume.personalInfo.phone, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColor.fromInt(0xFF334155))),
                          pw.Text(resume.personalInfo.address, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColor.fromInt(0xFF334155))),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),
                  pw.Divider(color: themeColor, thickness: 1.5),
                  pw.SizedBox(height: 12),

                  // About Section
                  _buildPdfHeaderLine("ABOUT ME", PdfColor.fromInt(0xFF0F172A), fontBold, dividerColor: themeColor),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    resume.personalInfo.bio,
                    style: pw.TextStyle(font: fontRegular, fontSize: 9.5, color: PdfColor.fromInt(0xFF334155)),
                  ),
                  pw.SizedBox(height: 18),

                  // Two columns layout for the rest
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Left Column: Experience (65%)
                      pw.Expanded(
                        flex: 65,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            _buildPdfHeaderLine("EXPERIENCE", PdfColor.fromInt(0xFF0F172A), fontBold, dividerColor: themeColor),
                            pw.SizedBox(height: 10),
                            ...resume.experience.map((exp) {
                              return pw.Padding(
                                padding: const pw.EdgeInsets.only(bottom: 12),
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Row(
                                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                      children: [
                                        pw.Text(exp.jobTitle, style: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColor.fromInt(0xFF0F172A))),
                                        pw.Text(exp.duration, style: pw.TextStyle(font: fontRegular, fontSize: 8, color: PdfColor.fromInt(0xFF64748B))),
                                      ],
                                    ),
                                    pw.SizedBox(height: 2),
                                    pw.Text(exp.company, style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: themeColor)),
                                    pw.SizedBox(height: 4),
                                    pw.Text(exp.description, style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColor.fromInt(0xFF334155))),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 20),
                      // Right Column: Education & Skills (35%)
                      pw.Expanded(
                        flex: 35,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            // Education
                            _buildPdfHeaderLine("EDUCATION", PdfColor.fromInt(0xFF0F172A), fontBold, dividerColor: themeColor),
                            pw.SizedBox(height: 10),
                            ...resume.education.map((edu) {
                              return pw.Padding(
                                padding: const pw.EdgeInsets.only(bottom: 8),
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(edu.degree, style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: PdfColor.fromInt(0xFF0F172A))),
                                    pw.Text(edu.school, style: pw.TextStyle(font: fontRegular, fontSize: 7.5, color: PdfColor.fromInt(0xFF334155))),
                                    pw.Text(edu.duration, style: pw.TextStyle(font: fontRegular, fontSize: 7, color: PdfColor.fromInt(0xFF64748B))),
                                  ],
                                ),
                              );
                            }),
                            pw.SizedBox(height: 15),

                            // Skills
                            _buildPdfHeaderLine("SKILLS", PdfColor.fromInt(0xFF0F172A), fontBold, dividerColor: themeColor),
                            pw.SizedBox(height: 10),
                            ...resume.skills.map((skill) {
                              return pw.Padding(
                                padding: const pw.EdgeInsets.only(bottom: 4),
                                child: pw.Text("• $skill", style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: PdfColor.fromInt(0xFF334155))),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        },
      ),
    );

    // Save and layout PDF print panel
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${resume.personalInfo.name.replaceAll(' ', '_')}_Resume.pdf',
    );
  }

  static pw.Widget _buildPdfHeaderLine(String text, PdfColor color, pw.Font font, {PdfColor? dividerColor}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          text,
          style: pw.TextStyle(
            font: font,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Container(
          width: 25,
          height: 1,
          color: dividerColor ?? color,
        ),
      ],
    );
  }

  static pw.Widget _buildPdfContactText(String text, PdfColor color, pw.Font font) {
    if (text.isEmpty) return pw.SizedBox();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: 8, color: color),
      ),
    );
  }
}
