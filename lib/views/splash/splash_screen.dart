import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/local_storage.dart';
import '../../core/utils/version_check.dart';
import '../home/home_screen.dart';
import '../tutorial/tutorial_screen.dart';
import '../profile/complete_profile_screen.dart';
import '../update/update_required_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    // 2.5s loading animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    )..addListener(() {
        setState(() {});
      });

    _progressController.forward().then((_) {
      _navigateToNext();
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _navigateToNext() async {
    // 1. Check for force updates
    final updateResult = await VersionChecker.checkForUpdate();
    
    if (!mounted) return;

    if (updateResult.shouldUpdate) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => UpdateRequiredScreen(updateUrl: updateResult.updateUrl),
        ),
      );
      return;
    }

    // 2. Normal flow navigation
    final prefs = await SharedPreferences.getInstance();
    final bool seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
    final bool seenProfileSetup = await LocalStorage.hasSeenProfileSetup();

    if (!mounted) return;

    Widget nextScreen;
    if (!seenOnboarding) {
      nextScreen = const TutorialScreen();
    } else if (!seenProfileSetup) {
      nextScreen = const CompleteProfileScreen(isEditMode: false);
    } else {
      nextScreen = const HomeScreen();
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Top Decorative Background Elements (Dots & Circle Vectors)
          Positioned(
            top: size.height * 0.08,
            left: 20,
            child: _buildDotsPattern(rows: 4, cols: 3),
          ),
          Positioned(
            top: size.height * 0.12,
            right: -50,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue.shade50.withOpacity(0.5), width: 12),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.48,
            right: 20,
            child: _buildDotsPattern(rows: 3, cols: 3),
          ),

          // 2. Floating Background Resumes (just above the blue curve)
          Positioned(
            bottom: size.height * 0.33,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Transform.rotate(
                  angle: -0.15,
                  child: _buildMockResumeSheet(opacity: 0.18),
                ),
                Transform.translate(
                  offset: const Offset(0, 15),
                  child: _buildMockResumeSheet(opacity: 0.25),
                ),
                Transform.rotate(
                  angle: 0.15,
                  child: _buildMockResumeSheet(opacity: 0.18),
                ),
              ],
            ),
          ),

          // 3. Central Brand Content
          Positioned(
            top: size.height * 0.15,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // App Logo
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: const DecorationImage(
                      image: AssetImage('assets/images/app_logo.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // App Name
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.outfit(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                    children: const [
                      TextSpan(
                        text: "Resume ",
                        style: TextStyle(color: AppColors.textDark),
                      ),
                      TextSpan(
                        text: "Maker",
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Subtitle
                Text(
                  "Create Professional Resumes in Minutes",
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                // Indicator dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 24,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 6,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 24,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 4. Bottom Curve and Features Layout
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: ConcaveCurveClipper(),
              child: Container(
                width: size.width,
                height: size.height * 0.38,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0052FF), Color(0xFF003EC5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 60, bottom: 20, left: 16, right: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Features Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildFeatureColumn(Icons.verified_user_outlined, "ATS Friendly"),
                          _buildFeatureDivider(),
                          _buildFeatureColumn(Icons.article_outlined, "Professional\nTemplates"),
                          _buildFeatureDivider(),
                          _buildFeatureColumn(Icons.border_color_outlined, "Easy to\nCustomize"),
                          _buildFeatureDivider(),
                          _buildFeatureColumn(Icons.file_download_outlined, "Download\nPDF"),
                        ],
                      ),
                      // Loading bar and Tagline
                      Column(
                        children: [
                          // Progress Bar
                          Container(
                            width: size.width * 0.6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _progressAnimation.value,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.5),
                                      blurRadius: 4,
                                      offset: const Offset(0, 0),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Bottom Tagline
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Building Your Success Story",
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 14,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper: Feature items
  Widget _buildFeatureColumn(IconData icon, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white.withOpacity(0.9),
              fontSize: 10,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureDivider() {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withOpacity(0.15),
    );
  }

  // Helper: Dots pattern
  Widget _buildDotsPattern({required int rows, required int cols}) {
    return Column(
      children: List.generate(rows, (r) {
        return Row(
          children: List.generate(cols, (c) {
            return Container(
              margin: const EdgeInsets.all(4),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      }),
    );
  }

  // Helper: Mock floating resume paper sheets
  Widget _buildMockResumeSheet({required double opacity}) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 70,
        height: 95,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 25,
                  height: 3,
                  color: Colors.grey.shade300,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(width: double.infinity, height: 2, color: Colors.grey.shade200),
            const SizedBox(height: 3),
            Container(width: double.infinity, height: 2, color: Colors.grey.shade200),
            const SizedBox(height: 3),
            Container(width: 30, height: 2, color: Colors.grey.shade200),
            const SizedBox(height: 8),
            Container(width: 20, height: 2, color: Colors.grey.shade300),
            const SizedBox(height: 4),
            Container(width: double.infinity, height: 1.5, color: Colors.grey.shade100),
            const SizedBox(height: 3),
            Container(width: double.infinity, height: 1.5, color: Colors.grey.shade100),
          ],
        ),
      ),
    );
  }
}

// 5. Clipper: Draws the concave curve boundary for the bottom container
class ConcaveCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    // Start at left height
    path.moveTo(0, 45);
    // Draw bezier curving down in middle, and ending at right height
    path.quadraticBezierTo(size.width * 0.5, 0, size.width, 45);
    // Line down to bottom-right
    path.lineTo(size.width, size.height);
    // Line to bottom-left
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
