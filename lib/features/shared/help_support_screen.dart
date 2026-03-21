import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../core/utils/helpers.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Help & Support', style: AppTextStyles.titleMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How can we help?', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 24),
            _SupportCard(
              icon: Icons.email_outlined,
              title: 'Email Support',
              subtitle: 'support@urbanserve.com',
              onTap: () {},
            ),
            _SupportCard(
              icon: Icons.phone_outlined,
              title: 'Call Us',
              subtitle: '+91 1800-123-4567',
              onTap: () => Helpers.makePhoneCall(context, '+911800123467'),
            ),
            _SupportCard(
              icon: Icons.chat_outlined,
              title: 'WhatsApp',
              subtitle: 'Chat with our support team',
              onTap: () => Helpers.openWhatsApp(
                  context,
                  '+919876543210',
                  message: 'Hi, I need help with UrbanServe.'),
            ),
            const SizedBox(height: 24),
            Text('FAQs', style: AppTextStyles.titleLarge),
            const SizedBox(height: 12),
            _FaqTile(
              question: 'How do I book a service?',
              answer:
                  'Browse categories or search for a service, select a provider, choose date and time, and confirm your booking.',
            ),
            _FaqTile(
              question: 'How do I cancel a booking?',
              answer:
                  'Go to My Bookings, select the booking you want to cancel, and tap Cancel Booking. Cancellation is available for pending bookings.',
            ),
            _FaqTile(
              question: 'How do I become a provider?',
              answer:
                  'Register an account and select "Provider" as your role. Complete the setup form with your details and service information.',
            ),
            _FaqTile(
              question: 'How do I switch between User and Provider roles?',
              answer:
                  'Go to your Profile and tap "Switch to User/Provider". Your data is preserved across role switches.',
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SupportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleSmall),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Text(question, style: AppTextStyles.bodyMedium),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(answer, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
