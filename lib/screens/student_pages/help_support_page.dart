import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/services/external_app_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  static const _email = 'webmaster@inderamahkota.kpm.edu.my';
  static const _phone = '09-5736304';
  static const _website = 'https://www.kpmim.edu.my/';

  Future<void> _emailSupport(BuildContext context) async {
    final opened = await ExternalAppService.openEmail(
      email: _email,
      subject: 'IM Trade support enquiry',
      body: 'Hello,\n\nI need assistance regarding IM Trade.\n\nIssue:\n',
    );
    if (!context.mounted) return;
    if (!opened) {
      await ExternalAppService.copyText(_email);
      if (!context.mounted) return;
      _message(context, 'No email app found. Support email copied.');
    }
  }

  Future<void> _callSupport(BuildContext context) async {
    final opened = await ExternalAppService.openPhone(_phone);
    if (!context.mounted) return;
    if (!opened) {
      await ExternalAppService.copyText(_phone);
      if (!context.mounted) return;
      _message(context, 'No phone app found. KPMIM number copied.');
    }
  }

  Future<void> _openWebsite(BuildContext context) async {
    final opened = await ExternalAppService.openWebsite(_website);
    if (!context.mounted || opened) return;

    await ExternalAppService.copyText(_website);
    if (!context.mounted) return;
    _message(
      context,
      'No browser could be opened. The KPMIM website address was copied.',
    );
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppTheme.goldSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(width: 0.6, color: AppTheme.goldBorder),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need help?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'For account approval, college-email or institutional enquiries, use the official KPM Indera Mahkota contact details below.',
                  style: TextStyle(height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.email_outlined,
                    color: AppTheme.teal,
                  ),
                  title: const Text(
                    'Email KPMIM',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(_email),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => _emailSupport(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppTheme.success,
                  ),
                  title: const Text(
                    'Call KPMIM',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('09-5736304 / 6346'),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => _callSupport(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.language_rounded,
                    color: AppTheme.kpmRed,
                  ),
                  title: const Text(
                    'KPMIM website',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Official college website'),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => _openWebsite(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'COMMON QUESTIONS',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ExpansionTile(
                  title: Text('Why can\'t I sign in?'),
                  childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      'Student accounts must use a verified college email and must be approved by an administrator. Check the message shown on the login page for the exact account status.',
                    ),
                  ],
                ),
                Divider(),
                ExpansionTile(
                  title: Text('Why does WhatsApp not open on the emulator?'),
                  childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      'Most Android emulators do not include WhatsApp. IM Trade will try the WhatsApp app, then a web link, and will copy the phone number and message if neither can be opened. For the most reliable end-to-end test, use a physical Android phone with WhatsApp installed.',
                    ),
                  ],
                ),
                Divider(),
                ExpansionTile(
                  title: Text('Does IM Trade process payments?'),
                  childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(
                      'No. Buyers and sellers arrange payment and meetup details directly. IM Trade currently manages listings and marketplace contact only.',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
