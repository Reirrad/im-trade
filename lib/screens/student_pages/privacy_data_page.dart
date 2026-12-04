import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';

class PrivacyDataPage extends StatelessWidget {
  const PrivacyDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & data')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: const [
          _InfoBanner(),
          SizedBox(height: 20),
          _PrivacySection(
            icon: Icons.person_outline_rounded,
            color: AppTheme.teal,
            title: 'Account information',
            text:
                'IM Trade stores your college email, student ID, name, username and optional WhatsApp number so your account and listings can be identified.',
          ),
          SizedBox(height: 12),
          _PrivacySection(
            icon: Icons.inventory_2_outlined,
            color: AppTheme.goldDark,
            title: 'Marketplace activity',
            text:
                'Listings, product images, saved items and reports are stored in Supabase so marketplace features can work across devices.',
          ),
          SizedBox(height: 12),
          _PrivacySection(
            icon: Icons.admin_panel_settings_outlined,
            color: AppTheme.kpmRed,
            title: 'Administrator access',
            text:
                'Administrators can review account approval information and marketplace analytics. Passwords are handled by Supabase Auth and are not stored in the public profile table.',
          ),
          SizedBox(height: 12),
          _PrivacySection(
            icon: Icons.chat_bubble_outline_rounded,
            color: AppTheme.success,
            title: 'WhatsApp contact',
            text:
                'When you choose to contact a seller, IM Trade opens WhatsApp or a web fallback. The app does not read your WhatsApp messages.',
          ),
          SizedBox(height: 20),
          Text(
            'This page describes the current IM Trade student project implementation. It is not a substitute for an institutional privacy notice.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.tealSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: 0.6, color: AppTheme.tealBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.privacy_tip_outlined, color: AppTheme.teal),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your marketplace account is tied to your approved college identity. Only provide information you are comfortable sharing with other marketplace users.',
              style: TextStyle(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    text,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
