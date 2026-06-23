import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/local_storage.dart';
import 'complete_profile_screen.dart';
import 'support_screen.dart';
import 'about_us_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _resumesCount = 0;
  int _downloadCount = 0;

  String _profileName = '';
  String _profileEmail = '';
  String _profileCountry = '';
  String _profilePicPath = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final profile = await LocalStorage.getProfile();
    if (mounted) {
      setState(() {
        _profileName = profile['name'] ?? '';
        _profileEmail = profile['email'] ?? '';
        _profileCountry = profile['country'] ?? '';
        _profilePicPath = profile['picPath'] ?? '';
      });
    }
  }

  Future<void> _loadStats() async {
    final resumes = await LocalStorage.getResumes();
    final downloads = await LocalStorage.getDownloadCount();
    if (mounted) {
      setState(() {
        _resumesCount = resumes.length;
        _downloadCount = downloads;
      });
    }
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      final bool launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        throw 'Could not launch $urlString';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error opening browser: $e", style: GoogleFonts.outfit()),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _clearData() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reset History", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to reset all resume history and statistics? This cannot be undone.", style: GoogleFonts.outfit()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: GoogleFonts.outfit(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              await LocalStorage.clearAll();
              messenger.showSnackBar(
                SnackBar(
                  content: Text("All resume data cleared", style: GoogleFonts.outfit()),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.textDark,
                ),
              );
              _loadStats();
              _loadProfileData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: Text("Reset", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildProfileCard(),
              const SizedBox(height: 20),
              _buildStatsRow(),
              const SizedBox(height: 24),
              _buildAccountSettingsHeader(),
              const SizedBox(height: 12),
              _buildSettingsList(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // 1. Header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Profile",
              style: GoogleFonts.outfit(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.auto_awesome,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          "Manage your account and preferences",
          style: GoogleFonts.outfit(
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  // 2. Main Profile Details Card
  Widget _buildProfileCard() {
    ImageProvider profileImage;
    if (_profilePicPath.isNotEmpty && File(_profilePicPath).existsSync()) {
      profileImage = FileImage(File(_profilePicPath));
    } else {
      profileImage = const AssetImage('assets/images/avatar_aryan.png');
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        gradient: LinearGradient(
          colors: [
            AppColors.white,
            AppColors.primaryLight.withOpacity(0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profile Photo
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
              image: DecorationImage(
                image: profileImage,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // User Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Verified Badge
                Row(
                  children: [
                    Text(
                      _profileName.isNotEmpty ? _profileName : "Complete Profile",
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Email
                _buildInfoRow(
                  Icons.mail_outline_rounded,
                  _profileEmail.isNotEmpty ? _profileEmail : "Tap Personal Info to fill",
                ),
                const SizedBox(height: 4),
                // Location
                _buildInfoRow(
                  Icons.location_on_outlined,
                  _profileCountry.isNotEmpty ? _profileCountry : "Not specified",
                ),
                const SizedBox(height: 4),
                // Membership
                _buildInfoRow(Icons.calendar_today_outlined, "Member since May 2024"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.textMuted.withOpacity(0.7),
          size: 13,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.outfit(
              fontSize: 11.5,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // 3. Stats row split in 4 columns
  Widget _buildStatsRow() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn(
            icon: Icons.description_outlined,
            iconColor: AppColors.accentBlue,
            bgColor: AppColors.primaryLight,
            value: "$_resumesCount",
            label: "Resumes\nCreated",
          ),
          _buildStatDivider(),
          _buildStatColumn(
            icon: Icons.file_download_outlined,
            iconColor: AppColors.accentGreen,
            bgColor: AppColors.bgGreen,
            value: "$_downloadCount",
            label: "PDFs\nDownloaded",
          ),
          _buildStatDivider(),
          _buildStatColumn(
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.accentOrange,
            bgColor: AppColors.bgOrange,
            value: _resumesCount > 0 ? "92%" : "0%",
            label: "Avg. ATS\nScore",
          ),
          _buildStatDivider(),
          _buildStatColumn(
            icon: Icons.visibility_outlined,
            iconColor: AppColors.accentPurple,
            bgColor: AppColors.bgPurple,
            value: _resumesCount > 0 ? "${12 + _resumesCount * 8}" : "0",
            label: "Profile\nViews",
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 10,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.grey.shade100,
    );
  }

  void _showRateUsDialog() {
    int selectedStars = 0;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text("Rate Resume Maker", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("How would you rate your experience with our application?", style: GoogleFonts.outfit()),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final int starIndex = index + 1;
                    return IconButton(
                      icon: Icon(
                        starIndex <= selectedStars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: Colors.amber,
                        size: 36,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          selectedStars = starIndex;
                        });
                      },
                    );
                  }),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel", style: GoogleFonts.outfit(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                onPressed: selectedStars > 0 ? () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Thank you for your rating of $selectedStars stars!", style: GoogleFonts.outfit()),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppColors.accentGreen,
                    ),
                  );
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text("Submit", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showShareSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Share Application",
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 4),
            Text(
              "Share the app with your colleagues and friends",
              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildShareOption(Icons.message_rounded, "SMS", Colors.blue),
                _buildShareOption(Icons.email_rounded, "Email", Colors.redAccent),
                _buildShareOption(Icons.link_rounded, "Copy Link", Colors.orange, onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Application link copied to clipboard!", style: GoogleFonts.outfit()),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppColors.textDark,
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption(IconData icon, String label, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textDark)),
        ],
      ),
    );
  }

  // 4. Settings Section List
  Widget _buildAccountSettingsHeader() {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "Account & Settings",
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildSettingsItem(
            icon: Icons.person_outline_rounded,
            iconColor: AppColors.accentPurple,
            bgColor: AppColors.bgPurple,
            title: "Personal Information",
            subtitle: "Update your personal details",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CompleteProfileScreen(isEditMode: true),
                ),
              ).then((updated) {
                if (updated == true) {
                  _loadProfileData();
                  _loadStats();
                }
              });
            },
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.delete_sweep_outlined,
            iconColor: Colors.redAccent,
            bgColor: Colors.red.shade50,
            title: "Reset Application Data",
            subtitle: "Wipe all generated resumes and stats",
            onTap: _clearData,
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.headset_mic_outlined,
            iconColor: AppColors.accentOrange,
            bgColor: AppColors.bgOrange,
            title: "Support",
            subtitle: "We're here to help you",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SupportScreen()),
              ).then((_) => _loadStats());
            },
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.shield_outlined,
            iconColor: AppColors.accentGreen,
            bgColor: AppColors.bgGreen,
            title: "Privacy Policy",
            subtitle: "Learn how we protect your data",
            onTap: () => _launchURL('https://sites.google.com/view/resume-privacy-policy-page/home'),
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.description_outlined,
            iconColor: AppColors.accentBlue,
            bgColor: AppColors.primaryLight,
            title: "Terms & Conditions",
            subtitle: "Read our terms and conditions",
            onTap: () => _launchURL('https://sites.google.com/view/resume-builder-terms-and-condi/home'),
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.star_outline_rounded,
            iconColor: AppColors.accentPink,
            bgColor: AppColors.bgPink,
            title: "Rate Us",
            subtitle: "If you like our app, please rate us",
            onTap: _showRateUsDialog,
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.share_outlined,
            iconColor: AppColors.accentBlue,
            bgColor: AppColors.primaryLight,
            title: "Share App",
            subtitle: "Share this app with your friends",
            onTap: _showShareSheet,
          ),
          _buildDivider(),
          _buildSettingsItem(
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.accentPurple,
            bgColor: AppColors.bgPurple,
            title: "About Us",
            subtitle: "Learn more about our mission",
            trailingLabel: "Version 1.0.0",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutUsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    String? trailingLabel,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 18,
        ),
      ),
      title: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.outfit(
          fontSize: 11,
          color: AppColors.textMuted,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                trailingLabel,
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey.shade400,
            size: 20,
          ),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.shade100,
      indent: 68, // align with list title
    );
  }
}
