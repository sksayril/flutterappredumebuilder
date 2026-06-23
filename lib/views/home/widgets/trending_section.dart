import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/template_model.dart';
import '../../../../core/constants/app_templates.dart';
import '../../editor/resume_form_screen.dart';

class TrendingSection extends StatefulWidget {
  final String activeCategory;
  final VoidCallback? onViewAllPressed;

  const TrendingSection({
    Key? key,
    required this.activeCategory,
    this.onViewAllPressed,
  }) : super(key: key);

  @override
  State<TrendingSection> createState() => _TrendingSectionState();
}

class _TrendingSectionState extends State<TrendingSection> {
  // Master list of templates matching the screenshot
  late List<TemplateModel> templates;

  @override
  void initState() {
    super.initState();
    templates = AppTemplates.defaultTemplates;
  }

  void _toggleLike(String id) {
    setState(() {
      templates = templates.map((temp) {
        if (temp.id == id) {
          return temp.copyWith(isLiked: !temp.isLiked);
        }
        return temp;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Filter templates based on category id
    final List<TemplateModel> filtered;
    if (widget.activeCategory == 'all') {
      filtered = templates.take(4).toList(); // show only first 4 as trending
    } else {
      filtered = templates.where((t) {
        if (widget.activeCategory == 'ats' && t.chipText == 'ATS Friendly') return true;
        if (widget.activeCategory == 'professional' && t.chipText == 'Popular') return true;
        if (widget.activeCategory == 'fresher' && t.chipText == 'Fresher') return true;
        if (widget.activeCategory == 'modern' && t.chipText == 'Modern') return true;
        if (widget.activeCategory == 'creative' && t.chipText == 'Creative') return true;
        return false;
      }).toList();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          // Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Trending Templates",
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              TextButton(
                onPressed: widget.onViewAllPressed,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  children: [
                    Text(
                      "View All",
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Template Grid
          filtered.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.49, // aspect ratio to fit the card layout
                  ),
                  itemBuilder: (context, index) {
                    final temp = filtered[index];
                    return _buildTemplateCard(temp);
                  },
                ),
        ],
      ),
    );
  }

  void _showPreviewDialog(BuildContext context, TemplateModel temp) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The image container with shadow
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: temp.imagePath != null
                  ? Image.asset(
                      temp.imagePath!,
                      fit: BoxFit.contain,
                    )
                  : Container(
                      height: 400,
                      color: Colors.white,
                      child: Center(
                        child: Icon(Icons.description, size: 100, color: Colors.grey.shade300),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            // Close button and Use Template button
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.cancel_rounded, color: Colors.white, size: 44),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ResumeFormScreen(template: temp),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    "Use Template",
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateCard(TemplateModel temp) {
    final tintColor = temp.sidebarColor.withOpacity(0.06);
    final borderColor = temp.sidebarColor.withOpacity(0.12);

    // Dynamic secondary chip selection
    List<Widget> chips = [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: temp.chipBgColor,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          temp.chipText,
          style: GoogleFonts.outfit(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: temp.chipColor,
          ),
        ),
      ),
    ];

    if (temp.chipText != "ATS Friendly") {
      chips.add(const SizedBox(width: 4));
      final bool isFirstChipBlue = temp.chipBgColor == AppColors.primaryLight;
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: isFirstChipBlue ? AppColors.bgGreen : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "ATS Friendly",
            style: GoogleFonts.outfit(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: isFirstChipBlue ? AppColors.accentGreen : AppColors.accentBlue,
            ),
          ),
        ),
      );
    } else {
      chips.add(const SizedBox(width: 4));
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            "Popular",
            style: GoogleFonts.outfit(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: AppColors.accentBlue,
            ),
          ),
        ),
      );
    }

    // Dynamic rating / downloads selection
    String rating = "4.9";
    String reviewsCount = "(2.3k)";
    String downloads = "12.6k";

    if (temp.id == 'temp-2') {
      rating = "4.8";
      reviewsCount = "(1.8k)";
      downloads = "8.7k";
    } else if (temp.id == 'temp-3') {
      rating = "4.7";
      reviewsCount = "(950)";
      downloads = "15.2k";
    } else if (temp.id == 'temp-4') {
      rating = "4.6";
      reviewsCount = "(1.2k)";
      downloads = "5.4k";
    } else {
      final int hash = temp.name.hashCode.abs();
      final double r = 4.5 + (hash % 5) * 0.1;
      final int reviews = 500 + (hash % 2000);
      final double d = 3.0 + (hash % 150) * 0.1;
      rating = r.toStringAsFixed(1);
      reviewsCount = "(${reviews > 1000 ? '${(reviews / 1000).toStringAsFixed(1)}k' : reviews})";
      downloads = "${d.toStringAsFixed(1)}k";
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top section: Mockup image area (Edge-to-edge BoxFit.fill)
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResumeFormScreen(template: temp),
                        ),
                      );
                    },
                    child: temp.imagePath != null
                        ? Image.asset(
                            temp.imagePath!,
                            fit: BoxFit.fill,
                          )
                        : Container(
                            color: tintColor,
                            child: const Center(
                              child: Icon(Icons.description, size: 40, color: Colors.grey),
                            ),
                          ),
                  ),
                ),
                // Like / Heart Icon
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _toggleLike(temp.id),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Icon(
                            temp.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: temp.isLiked ? Colors.red : Colors.grey.shade400,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom section: Info panel (white background container)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(15),
              ),
              border: Border(
                top: BorderSide(
                  color: borderColor,
                  width: 1,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Template Name
                Text(
                  temp.name,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Chips row
                Row(
                  children: chips,
                ),
                const SizedBox(height: 6),
                // Ratings and downloads row
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      "$rating $reviewsCount",
                      style: GoogleFonts.outfit(
                        fontSize: 9.5,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.file_download_outlined, color: AppColors.textMuted, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      downloads,
                      style: GoogleFonts.outfit(
                        fontSize: 9.5,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Action Buttons Row (Preview & Use Template)
                Row(
                  children: [
                    // Preview Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showPreviewDialog(context, temp),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary, width: 1.2),
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.visibility_outlined, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              "Preview",
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Use Template Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ResumeFormScreen(template: temp),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          "Use Template",
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.style_outlined, size: 40, color: Colors.grey.shade300),
            const SizedBox(height: 8),
            Text(
              "No templates found in this category",
              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
