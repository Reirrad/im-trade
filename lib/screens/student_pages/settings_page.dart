import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/screens/login_page.dart';
import 'package:im_trade/screens/student_pages/about_im_trade_page.dart';
import 'package:im_trade/screens/student_pages/change_password_page.dart';
import 'package:im_trade/screens/student_pages/edit_profile_page.dart';
import 'package:im_trade/screens/student_pages/help_support_page.dart';
import 'package:im_trade/screens/student_pages/privacy_data_page.dart';
import 'package:im_trade/services/auth_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to use IM Trade.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await AuthService.signOut();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          const _SectionLabel('Account'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.manage_accounts_outlined,
                  color: Color(0xFF007AFF),
                  title: 'Edit profile',
                  subtitle: 'Name, username and WhatsApp number',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditProfilePage(),
                      ),
                    );
                  },
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.password_rounded,
                  color: Color(0xFFFF9500),
                  title: 'Change password',
                  subtitle: 'Update your Supabase sign-in password',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('Privacy & support'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  color: Color(0xFF5856D6),
                  title: 'Privacy & data',
                  subtitle: 'Understand what information IM Trade stores',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PrivacyDataPage(),
                      ),
                    );
                  },
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  color: Color(0xFF34C759),
                  title: 'Help & support',
                  subtitle: 'KPMIM contact details and common questions',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HelpSupportPage(),
                      ),
                    );
                  },
                ),
                const Divider(),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  color: Color(0xFF8E8E93),
                  title: 'About IM Trade',
                  subtitle: 'App purpose, version and project information',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AboutIMTradePage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('Session'),
          const SizedBox(height: 8),
          Card(
            child: _SettingsTile(
              icon: Icons.logout_rounded,
              color: AppTheme.danger,
              title: 'Sign out',
              subtitle: 'End this IM Trade session',
              trailingIcon: Icons.logout_rounded,
              onTap: () => _signOut(context),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.tealSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 0.6, color: AppTheme.tealBorder),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppTheme.teal,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Account access is protected by college-email verification and administrator approval.',
                    style: TextStyle(fontSize: 12.5, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingIcon = Icons.chevron_right_rounded,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: Colors.white, size: 21),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: Icon(trailingIcon, color: AppTheme.textSecondary, size: 20),
      onTap: onTap,
    );
  }
}
