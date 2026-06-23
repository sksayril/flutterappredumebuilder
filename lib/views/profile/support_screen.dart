import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({Key? key}) : super(key: key);

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  
  final List<Map<String, String>> _faqs = [
    {
      'q': 'How do I download my resume as a PDF?',
      'a': 'After filling in your details and clicking "Generate", you will see a preview of your resume. Tap the "Download PDF" button at the bottom of the screen to open the native print dialog, where you can select "Save as PDF".'
    },
    {
      'q': 'Can I edit a resume I already created?',
      'a': 'Yes! Navigate to the "My Resumes" tab in the bottom bar. Locate the resume you want to edit and click the edit icon (pencil symbol) next to it. This will reload your saved data into the form for editing.'
    },
    {
      'q': 'Is my profile picture saved in high quality?',
      'a': 'Absolutely. When you upload a profile picture from your gallery, the application processes it and embeds the image in high-resolution directly in both the preview and generated PDF files.'
    },
    {
      'q': 'Are there limits on how many resumes I can create?',
      'a': 'No. You can create as many resumes as you need. All generated resumes are saved locally in your history list for quick access, modification, and download.'
    }
  ];

  final List<bool> _faqExpanded = [false, false, false, false];

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Message Sent", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          content: Text("Thank you for contacting support! We have received your inquiry and will get back to you shortly.", style: GoogleFonts.outfit()),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _emailController.clear();
                _messageController.clear();
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: Text("OK", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Help & Support",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: AppColors.white,
        elevation: 0.5,
        foregroundColor: AppColors.textDark,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Frequently Asked Questions"),
            const SizedBox(height: 12),
            _buildFaqList(),
            const SizedBox(height: 28),
            _buildSectionTitle("Contact Support"),
            const SizedBox(height: 12),
            _buildContactForm(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
    );
  }

  Widget _buildFaqList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _faqs.length,
        separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100),
        itemBuilder: (context, index) {
          final faq = _faqs[index];
          return ExpansionTile(
            title: Text(
              faq['q']!,
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
            ),
            childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            expandedAlignment: Alignment.topLeft,
            collapsedIconColor: AppColors.textMuted,
            iconColor: AppColors.primary,
            onExpansionChanged: (expanded) {
              setState(() {
                _faqExpanded[index] = expanded;
              });
            },
            children: [
              Text(
                faq['a']!,
                style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted, height: 1.4),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildContactForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Send Us a Message",
              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Email is required";
                }
                return null;
              },
              style: GoogleFonts.outfit(fontSize: 13),
              decoration: InputDecoration(
                labelText: "Email Address",
                labelStyle: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.email_outlined, size: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Message is required";
                }
                return null;
              },
              style: GoogleFonts.outfit(fontSize: 13),
              decoration: InputDecoration(
                labelText: "Write your message",
                labelStyle: GoogleFonts.outfit(fontSize: 12, color: AppColors.textMuted),
                alignLabelWithHint: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sendMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  "Submit Inquiry",
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
