import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/template_model.dart';
import 'mini_resume_card.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mock template data for the stacked preview
    final templateFront = TemplateModel(
      id: 'stack-front',
      name: 'James Anderson',
      author: 'James Anderson',
      profession: 'Software Engineer',
      sidebarColor: AppColors.accentBlue,
      chipText: 'ATS Friendly',
      chipColor: Colors.blue,
      chipBgColor: Colors.blue.shade50,
      hasLeftSidebar: true, // Show sidebar to match the screenshot
    );

    final templateMiddle = TemplateModel(
      id: 'stack-middle',
      name: 'David Wilson',
      author: 'David Wilson',
      profession: 'Product Designer',
      sidebarColor: AppColors.accentGreen,
      chipText: 'Creative',
      chipColor: Colors.green,
      chipBgColor: Colors.green.shade50,
      hasLeftSidebar: true,
    );

    final templateBack = TemplateModel(
      id: 'stack-back',
      name: 'Michael Brown',
      author: 'Michael Brown',
      profession: 'Marketing Manager',
      sidebarColor: Colors.indigo,
      chipText: 'Popular',
      chipColor: Colors.indigo,
      chipBgColor: Colors.indigo.shade50,
      hasLeftSidebar: true,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Decorative Sparkle 1 (above "Pick a Template")
        Positioned(
          left: 175,
          top: 10,
          child: Icon(
            Icons.star_rounded,
            size: 10,
            color: Colors.blue.shade200,
          ),
        ),
        // Decorative Sparkle 2 (near the right side of the stack)
        Positioned(
          right: -5,
          top: 85,
          child: Icon(
            Icons.star_rounded,
            size: 11,
            color: Colors.blue.shade200,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting & Title Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Content: Greetings and Blue CTA Card
                  Expanded(
                    flex: 54,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hello, Aryan 👋",
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.outfit(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                            ),
                            children: const [
                              TextSpan(
                                text: "Pick ",
                                style: TextStyle(color: AppColors.textDark),
                              ),
                              TextSpan(
                                text: "a Template",
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "and create your professional resume",
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Right Content: Stacked Resumes Preview
                  Expanded(
                    flex: 46,
                    child: SizedBox(
                      height: 200,
                      child: Stack(
                        alignment: Alignment.centerRight,
                        clipBehavior: Clip.none,
                        children: [
                          // Back Resume (Rotated & translated)
                          Positioned(
                            right: 32,
                            top: 10,
                            child: Transform.rotate(
                              angle: -0.15,
                              child: SizedBox(
                                width: 100,
                                child: MiniResumeCard(template: templateBack),
                              ),
                            ),
                          ),
                          // Middle Resume (Rotated less)
                          Positioned(
                            right: 18,
                            top: 5,
                            child: Transform.rotate(
                              angle: -0.06,
                              child: SizedBox(
                                width: 105,
                                child: MiniResumeCard(template: templateMiddle),
                              ),
                            ),
                          ),
                          // Front Resume (Direct)
                          Positioned(
                            right: 4,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SizedBox(
                                  width: 110,
                                  child: MiniResumeCard(template: templateFront),
                                ),
                                // Green check circle on the bottom right of the main template
                                Positioned(
                                  bottom: -2,
                                  right: -2,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: AppColors.accentGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: const Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
