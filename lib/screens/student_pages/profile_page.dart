import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:im_trade/models/profile_model.dart';
import 'package:im_trade/screens/login_page.dart';
import 'package:im_trade/screens/student_pages/my_listings_page.dart';
import 'package:im_trade/screens/student_pages/saved_items_page.dart';
import 'package:im_trade/screens/student_pages/seller_analytics_page.dart';
import 'package:im_trade/screens/student_pages/seller_orders_page.dart';
import 'package:im_trade/screens/student_pages/settings_page.dart';
import 'package:im_trade/services/auth_service.dart';
import 'package:im_trade/services/profile_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';
import 'package:im_trade/widgets/app_action_menu.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profileService = ProfileService();
  ProfileModel? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  final ImagePicker _imagePicker = ImagePicker();
  bool _photoBusy = false;

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppTheme.danger : null,
        ),
      );
  }

  Future<void> _changePhoto() async {
    if (_photoBusy) return;
    final hasPhoto = _profile?.profileImageUrl?.isNotEmpty == true;
    final choice = await showActionMenu<String>(
      context,
      title: 'Profile Photo',
      actions: [
        const ActionMenuItem(
          value: 'gallery',
          label: 'Choose from Gallery',
          icon: CupertinoIcons.photo_on_rectangle,
        ),
        if (hasPhoto)
          const ActionMenuItem(
            value: 'remove',
            label: 'Remove Photo',
            icon: CupertinoIcons.trash,
            destructive: true,
          ),
      ],
    );
    if (choice == null || !mounted) return;

    setState(() => _photoBusy = true);
    try {
      if (choice == 'remove') {
        await _profileService.removeProfileImage();
        _toast('Profile photo removed.');
      } else {
        final image = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
          maxWidth: 800,
          maxHeight: 800,
        );
        if (image == null) return;
        final bytes = await image.readAsBytes();
        final dot = image.name.lastIndexOf('.');
        final ext = dot < 0 ? 'jpg' : image.name.substring(dot + 1);
        await _profileService.uploadProfileImage(bytes: bytes, extension: ext);
        _toast('Profile photo updated.');
      }
      final profile = await _profileService.getCurrentProfile();
      if (mounted) setState(() => _profile = profile);
    } on PlatformException catch (error) {
      if (error.code != 'already_active') {
        _toast('Could not open the gallery.', error: true);
      }
    } catch (error) {
      _toast('Could not update profile photo. Please try again.', error: true);
      debugPrint('Profile photo error: $error');
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await _profileService.getCurrentProfile();
      if (mounted) setState(() => _profile = profile);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          width: 0.6,
                          color: const Color(0xFFF5C6C2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppTheme.danger,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text('Could not load profile.'),
                          ),
                          TextButton(
                            onPressed: _loadProfile,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  _ProfileHeader(
                    profile: _profile,
                    busy: _photoBusy,
                    onPhotoTap: _changePhoto,
                  ),
                  const SizedBox(height: 26),
                  const _SectionLabel('Selling'),
                  const SizedBox(height: 8),
                  _MenuGroup(
                    children: [
                      _MenuTile(
                        icon: Icons.inventory_2_outlined,
                        title: 'My Listings',
                        subtitle: 'Manage items you have posted',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyListingsPage(),
                          ),
                        ),
                      ),
                      const Divider(),
                      _MenuTile(
                        icon: Icons.insights_outlined,
                        title: 'Seller Analytics',
                        subtitle: 'Review your selling performance',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SellerAnalyticsPage(),
                          ),
                        ),
                      ),
                      const Divider(),
                      _MenuTile(
                        icon: Icons.receipt_long_outlined,
                        title: 'Seller Orders',
                        subtitle: 'Review and confirm buyer order requests',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SellerOrdersPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _SectionLabel('Account'),
                  const SizedBox(height: 8),
                  _MenuGroup(
                    children: [
                      _MenuTile(
                        icon: Icons.favorite_border_rounded,
                        title: 'Saved Items',
                        subtitle: 'Listings you want to revisit',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SavedItemsPage(),
                          ),
                        ),
                      ),
                      const Divider(),
                      _MenuTile(
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        subtitle: 'Profile and application preferences',
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsPage(),
                            ),
                          );
                          await _loadProfile();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _handleLogout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.danger,
                      side: const BorderSide(
                        width: 0.6,
                        color: Color(0xFFE6B8B5),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will need to sign in again to access IM Trade.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await AuthService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.busy,
    required this.onPhotoTap,
  });

  final ProfileModel? profile;
  final bool busy;
  final VoidCallback onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final name = profile?.fullName.trim().isNotEmpty == true
        ? profile!.fullName.trim()
        : 'IM Trade User';
    final username = profile?.username.trim() ?? '';
    final studentId = profile?.studentId?.trim().toUpperCase() ?? '';
    final phone = profile?.phoneNumber?.trim() ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: busy ? null : onPhotoTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: AppTheme.surfaceMuted,
                    backgroundImage:
                        profile?.profileImageUrl?.isNotEmpty == true
                        ? NetworkImage(profile!.profileImageUrl!)
                        : null,
                    child: profile?.profileImageUrl?.isNotEmpty == true
                        ? null
                        : Text(
                            _initials(name),
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                  if (busy)
                    const Positioned.fill(
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppTheme.navy,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                  if (username.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      '@$username',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (studentId.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _MetaLine(icon: Icons.badge_outlined, text: studentId),
                  ],
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    _MetaLine(icon: Icons.phone_outlined, text: phone),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'IM';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(child: Column(children: children));
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Icon(icon, size: 22),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppTheme.textSecondary,
      ),
      onTap: onTap,
    );
  }
}
