import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class BottomNavBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;

  const BottomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.onTabSelected,
  }) : super(key: key);

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_filled, "Home"),
            _buildNavItem(1, Icons.grid_view_rounded, "Templates"),
            _buildNavItem(2, Icons.folder_open_rounded, "My Resumes"),
            _buildNavItem(3, Icons.person_outline_rounded, "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = widget.selectedIndex == index;

    return GestureDetector(
      onTap: () => widget.onTabSelected(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              size: 20,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.outfit(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ] else ...[
              // Since the image has labels underneath or next to it for non-selected items,
              // let's look closely: "Home" has text, "Templates", "My Resumes", "Profile" also have text labels below or beside them?
              // Ah, looking at the image:
              // - Home (Home icon with text below or next to it? No, in the image, "Home" is a blue pill: icon on top, text "Home" below?
              // Let's check:
              // Row:
              // Home tab: Blue home icon, "Home" text below it. Underneath, a blue highlight line or blue background pill?
              // In the screenshot:
              // It's a vertical layout for all tabs!
              // Home tab has Home icon (blue) and "Home" text (blue) below. It sits in a soft blue background container pill (wider, rounded).
              // Other tabs: "Templates" (four squares icon, grey) with "Templates" text (grey) below.
              // "My Resumes" (folder icon, grey) with "My Resumes" text (grey) below.
              // "Profile" (person icon, grey) with "Profile" text (grey) below.
              // Yes! They all have labels below, but only the selected tab has blue color and a soft blue pill background container!
              // Let's implement that layout!
            ]
          ],
        ),
      ),
    );
  }
}

// Let's refine the item to match the vertical layout with pill background:
class PremiumBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;

  const PremiumBottomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.onTabSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTab(0, Icons.home_rounded, Icons.home_outlined, "Home"),
            _buildTab(1, Icons.grid_view_rounded, Icons.grid_view_outlined, "Templates"),
            _buildTab(2, Icons.folder_rounded, Icons.folder_open_outlined, "My Resumes"),
            _buildTab(3, Icons.person_rounded, Icons.person_outline_rounded, "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(int index, IconData selectedIcon, IconData unselectedIcon, String label) {
    final bool isSelected = selectedIndex == index;
    final Color color = isSelected ? AppColors.primary : AppColors.textMuted.withOpacity(0.65);
    final IconData icon = isSelected ? selectedIcon : unselectedIcon;

    return InkWell(
      onTap: () => onTabSelected(index),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 9.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
