import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/hero_section.dart';
import 'widgets/categories_section.dart';
import 'widgets/trending_section.dart';
import 'widgets/promo_banner.dart';
import 'widgets/bottom_nav_bar.dart';
import '../templates/templates_screen.dart';
import '../profile/profile_screen.dart';
import '../resumes/my_resumes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  String _activeCategory = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: PremiumBottomNavBar(
        selectedIndex: _currentTab,
        onTabSelected: (index) {
          setState(() {
            _currentTab = index;
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    // If Templates tab, render full screen
    if (_currentTab == 1) {
      return const TemplatesScreen();
    }
    // If My Resumes tab, render list
    if (_currentTab == 2) {
      return MyResumesScreen(
        onExploreTemplates: () {
          setState(() {
            _currentTab = 1;
          });
        },
      );
    }
    // If Profile tab, render full screen
    if (_currentTab == 3) {
      return const ProfileScreen();
    }
    // If other placeholder tabs
    if (_currentTab != 0) {
      return _buildPlaceholderScreen();
    }

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeroSection(),
            const SizedBox(height: 10),
            CategoriesSection(
              selectedCategoryId: _activeCategory,
              onCategorySelected: (catId) {
                setState(() {
                  _activeCategory = catId;
                });
              },
            ),
            const SizedBox(height: 8),
            TrendingSection(
              activeCategory: _activeCategory,
              onViewAllPressed: () {
                setState(() {
                  _currentTab = 1;
                });
              },
            ),
            const SizedBox(height: 8),
            const PromoBanner(),
            const SizedBox(height: 24), // spacing below banner before bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderScreen() {
    String tabTitle = "";
    IconData tabIcon = Icons.help_outline;

    switch (_currentTab) {
      case 2:
        tabTitle = "My Resumes Screen";
        tabIcon = Icons.folder_open_rounded;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(tabIcon, size: 64, color: AppColors.textMuted.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            tabTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "This section will contain your personal $tabTitle content.",
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
