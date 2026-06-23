import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../profile/complete_profile_screen.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({Key? key}) : super(key: key);

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const CompleteProfileScreen(isEditMode: false),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030712), // Dark midnight blue background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF030A24), Color(0xFF090D1E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // PageView content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildPageOne(),
                    _buildPageTwo(),
                    _buildPageThree(),
                  ],
                ),
              ),
              // Bottom Indicator and Actions
              _buildBottomControls(),
            ],
          ),
        ),
      ),
    );
  }

  // SLIDE 1: Choose Template Page Mockup
  Widget _buildPageOne() {
    return _buildPageLayout(
      stepNumber: "1",
      titlePrefix: "CREATE YOUR ",
      titleHighlight: "PERFECT RESUME",
      titleSuffix: "\nIN MINUTES",
      subtitle: "Build a professional resume that gets you noticed.",
      leftWidget: _buildPhoneMockup(
        title: "Choose Template",
        child: Column(
          children: [
            // Mock Category selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMockTag("All", isSelected: true),
                _buildMockTag("Modern", isSelected: false),
                _buildMockTag("Professional", isSelected: false),
                _buildMockTag("Creative", isSelected: false),
              ],
            ),
            const SizedBox(height: 8),
            // Mock Resume Cards Grid (2x2)
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.7,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildMiniMockCard("Rahul Kumar", "Software Engineer", const Color(0xFF0A192F)),
                  _buildMiniMockCard("Rahul Kumar", "Marketing Manager", const Color(0xFF10B981)),
                  _buildMiniMockCard("Rahul Kumar", "UI/UX Designer", const Color(0xFFEC4899)),
                  _buildMiniMockCard("Rahul Kumar", "Data Analyst", const Color(0xFF8B5CF6)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Choose Button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  "Use This Template",
                  style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
      rightItems: [
        _buildFeatureItem(Icons.style, AppColors.accentPurple, "100+ Professional Templates", "ATS friendly templates for every industry."),
        _buildFeatureItem(Icons.edit, AppColors.accentBlue, "Easy Customization", "Edit text, colors, fonts and sections with simple steps."),
        _buildFeatureItem(Icons.verified_user, AppColors.accentGreen, "ATS Optimized", "Our templates are ATS friendly to increase your chances."),
        _buildFeatureItem(Icons.dashboard_customize, AppColors.accentOrange, "Your Resume, Your Way", "Choose, customize and create a resume that represents you."),
        _buildFeatureItem(Icons.cloud_download, AppColors.accentPink, "Export in Multiple Formats", "Download your resume in PDF and share anywhere."),
      ],
    );
  }

  // SLIDE 2: Dashboard Page Mockup
  Widget _buildPageTwo() {
    return _buildPageLayout(
      stepNumber: "2",
      titlePrefix: "POWERFUL TOOLS ",
      titleHighlight: "TO BOOST YOUR CAREER",
      titleSuffix: "",
      subtitle: "Smart features to make your job search easier, faster and more effective.",
      leftWidget: _buildPhoneMockup(
        title: "Dashboard",
        child: Column(
          children: [
            // Resume Score Circular Card
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Resume Score",
                          style: GoogleFonts.outfit(fontSize: 9, color: Colors.white70),
                        ),
                        Text(
                          "85%",
                          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Great Score! 🎉",
                          style: GoogleFonts.outfit(fontSize: 8, color: Colors.greenAccent, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  // Progress Ring
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.greenAccent, width: 3),
                    ),
                    child: const Center(
                      child: Text("85", style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Tools list
            Expanded(
              child: Column(
                children: [
                  _buildDashboardToolItem(Icons.analytics, Colors.greenAccent, "ATS Score Checker", "Check & improve score", "92"),
                  _buildDashboardToolItem(Icons.auto_awesome, Colors.blueAccent, "AI Resume Builder", "Get smart suggestions", null),
                  _buildDashboardToolItem(Icons.description, Colors.pinkAccent, "Cover Letter Generator", "Create cover letters", null),
                  _buildDashboardToolItem(Icons.business_center, Colors.orangeAccent, "Job Matcher", "Find matching jobs", null),
                ],
              ),
            ),
          ],
        ),
      ),
      rightItems: [
        _buildFeatureItem(Icons.trending_up, AppColors.accentGreen, "Improve & Analyze", "Get detailed insights and improve step by step."),
        _buildFeatureItem(Icons.auto_awesome, AppColors.accentBlue, "AI Powered", "Smart AI tools to write better, faster and more effectively."),
        _buildFeatureItem(Icons.article, AppColors.accentPink, "Professional Docs", "Create resumes and cover letters that make you stand out."),
        _buildFeatureItem(Icons.work_outline, AppColors.accentOrange, "Find Better Jobs", "Discover relevant job opportunities matching your profile."),
      ],
    );
  }

  // SLIDE 3: My Resumes Page Mockup
  Widget _buildPageThree() {
    return _buildPageLayout(
      stepNumber: "3",
      titlePrefix: "MANAGE & SHARE ",
      titleHighlight: "YOUR RESUME ANYWHERE",
      titleSuffix: "",
      subtitle: "Download, share and manage your resumes with ease.",
      leftWidget: _buildPhoneMockup(
        title: "My Resumes",
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMockTag("All (4)", isSelected: true),
                _buildMockTag("Created (2)", isSelected: false),
                _buildMockTag("Downloaded (2)", isSelected: false),
              ],
            ),
            const SizedBox(height: 8),
            // Resumes list
            Expanded(
              child: Column(
                children: [
                  _buildResumeListItem("Software Engineer", "temp-3", const Color(0xFF0F172A)),
                  _buildResumeListItem("Marketing Manager", "temp-1", const Color(0xFF1E293B)),
                  _buildResumeListItem("Data Analyst", "temp-4", const Color(0xFF0F172A)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            // Bottom Sheet Share icons
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMockShareIcon(Icons.message, Colors.green, "WhatsApp"),
                  _buildMockShareIcon(Icons.mail, Colors.indigo, "Email"),
                  _buildMockShareIcon(Icons.share, Colors.blue, "LinkedIn"),
                ],
              ),
            ),
          ],
        ),
      ),
      rightItems: [
        _buildFeatureItem(Icons.folder, AppColors.accentPurple, "All in One Place", "Organize multiple resumes and versions in one place."),
        _buildFeatureItem(Icons.cloud_download, AppColors.accentBlue, "Download Anytime", "Download your resume in high-quality PDF format."),
        _buildFeatureItem(Icons.share_outlined, AppColors.accentGreen, "Share Instantly", "Share your resume via WhatsApp, Email, LinkedIn and more."),
        _buildFeatureItem(Icons.lock, AppColors.accentOrange, "Private & Secure", "Your data is safe with enterprise-grade security."),
        _buildFeatureItem(Icons.history, AppColors.accentPink, "Version History", "Track and manage all your resume versions easily."),
        _buildFeatureItem(Icons.mode_edit_outline, AppColors.accentBlue, "Edit Anytime", "Make changes to your resume anytime and keep it up-to-date."),
      ],
    );
  }

  // Base Slide Layout Builder
  Widget _buildPageLayout({
    required String stepNumber,
    required String titlePrefix,
    required String titleHighlight,
    required String titleSuffix,
    required String subtitle,
    required Widget leftWidget,
    required List<Widget> rightItems,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          // Step Circular Badge
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0F172A),
              border: Border.all(color: AppColors.accentPurple, width: 2),
              boxShadow: [
                BoxShadow(color: AppColors.accentPurple.withOpacity(0.3), blurRadius: 10),
              ],
            ),
            child: Center(
              child: Text(
                stepNumber,
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Heading Text
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                height: 1.25,
                color: Colors.white,
              ),
              children: [
                TextSpan(text: titlePrefix),
                TextSpan(
                  text: titleHighlight,
                  style: const TextStyle(color: Colors.amberAccent),
                ),
                TextSpan(text: titleSuffix),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Subtitle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              subtitle,
              style: GoogleFonts.outfit(color: Colors.white70, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          // Horizontal Split Row: Phone on left, Features on right
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Phone Mockup (Left Column) - constrained to 42% width
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.42,
                  child: leftWidget,
                ),
                const SizedBox(width: 16),
                // Feature list (Right Column) - takes remaining space
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: rightItems,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Phone Mockup wrapper
  Widget _buildPhoneMockup({required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F19),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade800, width: 3.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 15, offset: const Offset(0, 10)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 0.48,
        child: Column(
          children: [
            // Top Notch / Status Bar
            Container(
              height: 18,
              color: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("9:41", style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                  Container(
                    width: 25,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Icon(Icons.wifi, color: Colors.white, size: 7),
                ],
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: const Color(0xFF0F172A),
              child: Row(
                children: [
                  const Icon(Icons.arrow_back_ios, color: Colors.white, size: 8),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.outfit(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Icon(Icons.tune, color: Colors.white, size: 8),
                ],
              ),
            ),
            // Inside screen
            Expanded(
              child: Container(
                color: const Color(0xFF020617),
                padding: const EdgeInsets.all(8),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Miniature mockup helper items
  Widget _buildMockTag(String text, {required bool isSelected}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 6, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMiniMockCard(String author, String profession, Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              color: Colors.white,
              child: Row(
                children: [
                  Container(width: 8, color: accentColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: double.infinity, height: 1.5, color: Colors.grey.shade300),
                        const SizedBox(height: 1),
                        Container(width: 15, height: 1.5, color: Colors.grey.shade300),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(author, style: const TextStyle(fontSize: 4.5, color: Colors.white70, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          Text(profession, style: const TextStyle(fontSize: 3.5, color: Colors.white30), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildDashboardToolItem(IconData icon, Color color, String title, String subtitle, String? score) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
            child: Icon(icon, color: color, size: 10),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.outfit(fontSize: 7.5, color: Colors.white, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                Text(subtitle, style: GoogleFonts.outfit(fontSize: 6, color: Colors.white60), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (score != null)
            Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
              child: Text(score, style: const TextStyle(fontSize: 6, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildResumeListItem(String profession, String templateId, Color bg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(width: 8, height: 12, color: bg),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profession, style: GoogleFonts.outfit(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
                Text("Updated 20 May 2024", style: GoogleFonts.outfit(fontSize: 5.5, color: Colors.white60)),
              ],
            ),
          ),
          const Icon(Icons.more_vert, size: 8, color: Colors.white60),
        ],
      ),
    );
  }

  Widget _buildMockShareIcon(IconData icon, Color color, String name) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          child: Icon(icon, color: Colors.white, size: 8),
        ),
        const SizedBox(height: 1.5),
        Text(name, style: const TextStyle(fontSize: 5, color: Colors.white60)),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, Color color, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(fontSize: 10, color: Colors.white70, height: 1.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Onboarding Footer controls (Dots, Back/Skip, Next/Get Started)
  Widget _buildBottomControls() {
    final bool isLastPage = _currentPage == 2;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          // Dot Indicator Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              final bool isSelected = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isSelected ? 8 : 6,
                height: isSelected ? 8 : 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.accentPurple : Colors.grey.shade700,
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(color: AppColors.accentPurple.withOpacity(0.5), blurRadius: 6),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          // Action Buttons Row
          Row(
            children: [
              // Left button: Skip or Back
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade800, width: 1.5),
                  ),
                  child: TextButton(
                    onPressed: () {
                      if (_currentPage > 0) {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _completeOnboarding();
                      }
                    },
                    style: TextButton.styleFrom(splashFactory: NoSplash.splashFactory),
                    child: Text(
                      _currentPage > 0 ? "BACK" : "SKIP",
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Right button: Next or Get Started (Gradient purple)
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextButton(
                    onPressed: () {
                      if (isLastPage) {
                        _completeOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      splashFactory: NoSplash.splashFactory,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLastPage ? "GET STARTED" : "NEXT",
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
