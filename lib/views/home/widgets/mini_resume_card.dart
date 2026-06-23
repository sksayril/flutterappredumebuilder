import 'package:flutter/material.dart';
import '../../../../models/template_model.dart';
import '../../../../core/theme/app_theme.dart';

class MiniResumeCard extends StatelessWidget {
  final TemplateModel template;

  const MiniResumeCard({
    Key? key,
    required this.template,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Tinted color matching the template theme color to create a premium cardboard effect
    final tintColor = template.sidebarColor.withOpacity(0.07);
    final borderColor = template.sidebarColor.withOpacity(0.14);

    return Container(
      decoration: BoxDecoration(
        color: tintColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10), // Generous padding to create the floating paper effect
      child: AspectRatio(
        aspectRatio: 0.707, // A4 paper ratio for the floating sheet
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: template.imagePath != null
              ? Image.asset(
                  template.imagePath!,
                  fit: BoxFit.fill,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback in case of missing asset
                    return FittedBox(
                      fit: BoxFit.fill,
                      child: SizedBox(
                        width: 150,
                        height: 212,
                        child: template.hasLeftSidebar
                            ? _buildSidebarLayout()
                            : _buildCleanLayout(),
                      ),
                    );
                  },
                )
              : FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox(
                    width: 150,
                    height: 212,
                    child: template.hasLeftSidebar
                        ? _buildSidebarLayout()
                        : _buildCleanLayout(),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSidebarLayout() {
    final bool isDarkSidebar = template.darkBlockColor != null;
    final Color sideBg = isDarkSidebar ? template.darkBlockColor! : template.sidebarColor;
    final Color sideTextColor = isDarkSidebar ? Colors.white70 : Colors.white;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sidebar (38% width)
        Expanded(
          flex: 38,
          child: Container(
            color: sideBg,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Photo Placeholder
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isDarkSidebar ? Colors.orange.shade300 : Colors.blue.shade100,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.person,
                        size: 14,
                        color: isDarkSidebar ? Colors.black87 : Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Mock Contact Section
                  _buildMockHeaderLine("CONTACT", sideTextColor),
                  const SizedBox(height: 3),
                  _buildMockTextLine(width: double.infinity, color: sideTextColor.withOpacity(0.6)),
                  _buildMockTextLine(width: double.infinity, color: sideTextColor.withOpacity(0.6)),
                  _buildMockTextLine(width: 18, color: sideTextColor.withOpacity(0.6)),
                  const SizedBox(height: 8),
                  // Mock Education Section
                  _buildMockHeaderLine("EDUCATION", sideTextColor),
                  const SizedBox(height: 3),
                  _buildMockTextLine(width: double.infinity, color: sideTextColor.withOpacity(0.8)),
                  _buildMockTextLine(width: 14, color: sideTextColor.withOpacity(0.5)),
                  const SizedBox(height: 6),
                  // Mock Skills Section
                  _buildMockHeaderLine("SKILLS", sideTextColor),
                  const SizedBox(height: 3),
                  _buildMockTextLine(width: 16, color: sideTextColor.withOpacity(0.7)),
                  _buildMockTextLine(width: 20, color: sideTextColor.withOpacity(0.7)),
                  _buildMockTextLine(width: 12, color: sideTextColor.withOpacity(0.7)),
                ],
              ),
            ),
          ),
        ),
        // Main Body (62% width)
        Expanded(
          flex: 62,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name Header
                Text(
                  template.author.toUpperCase(),
                  style: TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  template.profession.toUpperCase(),
                  style: TextStyle(
                    fontSize: 5,
                    fontWeight: FontWeight.w600,
                    color: template.sidebarColor,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 6),
                // About Me
                _buildMockHeaderLine("ABOUT ME", AppColors.textDark),
                const SizedBox(height: 3),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade300),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade300),
                _buildMockTextLine(width: 35, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                // Experience
                _buildMockHeaderLine("EXPERIENCE", AppColors.textDark),
                const SizedBox(height: 4),
                // Exp 1
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMockTextLine(width: 25, color: AppColors.textDark.withOpacity(0.8), height: 3),
                    _buildMockTextLine(width: 12, color: Colors.grey.shade400, height: 2),
                  ],
                ),
                const SizedBox(height: 2),
                _buildMockTextLine(width: 20, color: Colors.grey.shade300, height: 2),
                const SizedBox(height: 2),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade200, height: 2),
                _buildMockTextLine(width: 30, color: Colors.grey.shade200, height: 2),
                const SizedBox(height: 6),
                // Exp 2
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMockTextLine(width: 22, color: AppColors.textDark.withOpacity(0.8), height: 3),
                    _buildMockTextLine(width: 12, color: Colors.grey.shade400, height: 2),
                  ],
                ),
                const SizedBox(height: 2),
                _buildMockTextLine(width: 18, color: Colors.grey.shade300, height: 2),
                const SizedBox(height: 2),
                _buildMockTextLine(width: 25, color: Colors.grey.shade200, height: 2),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCleanLayout() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left thin column (32% width)
          Expanded(
            flex: 32,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mini avatar
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.person, size: 12, color: Colors.teal),
                  ),
                ),
                const SizedBox(height: 10),
                _buildMockHeaderLine("CONTACT", AppColors.textDark),
                const SizedBox(height: 3),
                _buildMockTextLine(width: 18, color: Colors.grey.shade300),
                _buildMockTextLine(width: 22, color: Colors.grey.shade300),
                _buildMockTextLine(width: 14, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                _buildMockHeaderLine("EDUCATION", AppColors.textDark),
                const SizedBox(height: 3),
                _buildMockTextLine(width: 20, color: Colors.grey.shade300),
                _buildMockTextLine(width: 14, color: Colors.grey.shade200),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Divider
          Container(
            width: 0.5,
            color: Colors.grey.shade200,
            height: double.infinity,
          ),
          const SizedBox(width: 6),
          // Right thick column (68% width)
          Expanded(
            flex: 68,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.author.toUpperCase(),
                  style: TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  template.profession.toUpperCase(),
                  style: TextStyle(
                    fontSize: 5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 8),
                _buildMockHeaderLine("ABOUT ME", AppColors.textDark),
                const SizedBox(height: 3),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade200),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade200),
                _buildMockTextLine(width: 25, color: Colors.grey.shade200),
                const SizedBox(height: 10),
                _buildMockHeaderLine("EXPERIENCE", AppColors.textDark),
                const SizedBox(height: 3),
                _buildMockTextLine(width: 30, color: AppColors.textDark.withOpacity(0.8), height: 3),
                _buildMockTextLine(width: 22, color: Colors.grey.shade300, height: 2),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade100, height: 2),
                const SizedBox(height: 4),
                _buildMockTextLine(width: 28, color: AppColors.textDark.withOpacity(0.8), height: 3),
                _buildMockTextLine(width: 20, color: Colors.grey.shade300, height: 2),
                _buildMockTextLine(width: double.infinity, color: Colors.grey.shade100, height: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Micro layout helpers
  Widget _buildMockHeaderLine(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 4,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 1),
          Container(
            width: 8,
            height: 0.6,
            color: color.withOpacity(0.4),
          ),
        ],
      ),
    );
  }

  Widget _buildMockTextLine({required double width, required Color color, double height = 2}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
