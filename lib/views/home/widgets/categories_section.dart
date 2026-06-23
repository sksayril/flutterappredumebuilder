import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../models/category_model.dart';

class CategoriesSection extends StatelessWidget {
  final String selectedCategoryId;
  final Function(String) onCategorySelected;

  CategoriesSection({
    Key? key,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  }) : super(key: key);

  final List<CategoryModel> categories = [
    CategoryModel(
      id: 'all',
      title: 'All Templates',
      icon: Icons.grid_view_rounded,
      color: AppColors.primary,
      bgColor: AppColors.primaryLight,
    ),
    CategoryModel(
      id: 'ats',
      title: 'ATS Friendly',
      icon: Icons.verified_user_outlined,
      color: AppColors.accentGreen,
      bgColor: AppColors.bgGreen,
    ),
    CategoryModel(
      id: 'professional',
      title: 'Professional',
      icon: Icons.business_center_outlined,
      color: AppColors.accentPurple,
      bgColor: AppColors.bgPurple,
    ),
    CategoryModel(
      id: 'fresher',
      title: 'Fresher',
      icon: Icons.school_outlined,
      color: AppColors.accentYellow,
      bgColor: AppColors.bgYellow,
    ),
    CategoryModel(
      id: 'modern',
      title: 'Modern',
      icon: Icons.laptop_chromebook_rounded,
      color: AppColors.accentOrange,
      bgColor: AppColors.bgOrange,
    ),
    CategoryModel(
      id: 'creative',
      title: 'Creative',
      icon: Icons.palette_outlined,
      color: AppColors.accentPink,
      bgColor: AppColors.bgPink,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 104,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final bool isSelected = cat.id == selectedCategoryId;

              // Match mockup coloring rules
              final Color borderCol = isSelected ? cat.color : Colors.grey.shade200;
              final Color textCol = isSelected ? cat.color : AppColors.textMuted;
              final Color iconCol = cat.color; // retains distinct color as shown in mockup

              return GestureDetector(
                onTap: () {
                  onCategorySelected(cat.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(left: 6, right: 6, top: 4, bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  width: 82,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderCol,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isSelected ? 0.05 : 0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        cat.icon,
                        color: iconCol,
                        size: 22,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cat.title,
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: textCol,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
