import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:material_ui/material_ui.dart' as m show Icon;

/// App icon widget, a replacement for the Material [Icon] widget.
///
/// It keeps the same constructor, so no screen layout changes. Known Material
/// icons are drawn with the matching Cupertino (SF Symbols like) glyph, and
/// icons that have an obvious "origin" colour (heart red, phone green, mail
/// blue, ...) use it unless the caller passes a colour or the icon sits inside
/// a button, app bar or navigation bar that already sets its own icon colour.
class Icon extends StatelessWidget {
  const Icon(this.icon, {super.key, this.size, this.color, this.semanticLabel});

  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  static final Map<IconData, _I> _map = <IconData, _I>{
    Icons.error_outline_rounded: _I(
      CupertinoIcons.exclamationmark_circle,
      Color(0xFFFF3B30),
    ),
    Icons.error_outline: _I(
      CupertinoIcons.exclamationmark_circle,
      Color(0xFFFF3B30),
    ),
    Icons.inventory_2_outlined: _I(CupertinoIcons.cube_box, Color(0xFFA2845E)),
    Icons.visibility_outlined: _I(CupertinoIcons.eye, null),
    Icons.visibility_off_outlined: _I(CupertinoIcons.eye_slash, null),
    Icons.refresh_rounded: _I(CupertinoIcons.arrow_clockwise, null),
    Icons.refresh: _I(CupertinoIcons.arrow_clockwise, null),
    Icons.receipt_long_outlined: _I(CupertinoIcons.doc_text, Color(0xFF5AC8FA)),
    Icons.description: _I(CupertinoIcons.doc_text, Color(0xFF5AC8FA)),
    Icons.image_outlined: _I(CupertinoIcons.photo, Color(0xFFFF2D55)),
    Icons.image: _I(CupertinoIcons.photo, Color(0xFFFF2D55)),
    Icons.broken_image_outlined: _I(CupertinoIcons.photo, Color(0xFFFF2D55)),
    Icons.favorite_border_rounded: _I(CupertinoIcons.heart, Color(0xFFFF3B30)),
    Icons.favorite_border: _I(CupertinoIcons.heart, Color(0xFFFF3B30)),
    Icons.favorite_rounded: _I(CupertinoIcons.heart_fill, Color(0xFFFF3B30)),
    Icons.favorite: _I(CupertinoIcons.heart_fill, Color(0xFFFF3B30)),
    Icons.verified_user_outlined: _I(
      CupertinoIcons.checkmark_shield,
      Color(0xFF007AFF),
    ),
    Icons.verified_outlined: _I(
      CupertinoIcons.checkmark_seal,
      Color(0xFF007AFF),
    ),
    Icons.verified: _I(CupertinoIcons.checkmark_seal, Color(0xFF007AFF)),
    Icons.storefront_outlined: _I(CupertinoIcons.bag, Color(0xFFFF9500)),
    Icons.storefront_rounded: _I(CupertinoIcons.bag_fill, Color(0xFFFF9500)),
    Icons.storefront: _I(CupertinoIcons.bag_fill, Color(0xFFFF9500)),
    Icons.shopping_bag_outlined: _I(CupertinoIcons.bag, Color(0xFFFF9500)),
    Icons.shopping_bag: _I(CupertinoIcons.bag, Color(0xFFFF9500)),
    Icons.person_outline_rounded: _I(CupertinoIcons.person, null),
    Icons.person_outline: _I(CupertinoIcons.person, null),
    Icons.person_rounded: _I(CupertinoIcons.person_fill, null),
    Icons.person: _I(CupertinoIcons.person_fill, null),
    Icons.chat_bubble_outline_rounded: _I(
      CupertinoIcons.chat_bubble,
      Color(0xFF34C759),
    ),
    Icons.chat: _I(CupertinoIcons.chat_bubble_fill, Color(0xFF34C759)),
    Icons.phone_outlined: _I(CupertinoIcons.phone, Color(0xFF34C759)),
    Icons.phone: _I(CupertinoIcons.phone, Color(0xFF34C759)),
    Icons.location_on_outlined: _I(
      CupertinoIcons.location_solid,
      Color(0xFFFF3B30),
    ),
    Icons.chevron_right_rounded: _I(CupertinoIcons.chevron_right, null),
    Icons.lock_outline_rounded: _I(CupertinoIcons.lock, null),
    Icons.lock_reset_outlined: _I(CupertinoIcons.lock_rotation, null),
    Icons.password_rounded: _I(CupertinoIcons.lock_shield, Color(0xFF007AFF)),
    Icons.logout_rounded: _I(
      CupertinoIcons.square_arrow_right,
      Color(0xFFFF3B30),
    ),
    Icons.check_circle_outline_rounded: _I(
      CupertinoIcons.checkmark_circle,
      Color(0xFF34C759),
    ),
    Icons.check_circle_outline: _I(
      CupertinoIcons.checkmark_circle,
      Color(0xFF34C759),
    ),
    Icons.check_circle: _I(
      CupertinoIcons.checkmark_circle_fill,
      Color(0xFF34C759),
    ),
    Icons.open_in_new_rounded: _I(
      CupertinoIcons.arrow_up_right_square,
      Color(0xFF007AFF),
    ),
    Icons.search: _I(CupertinoIcons.search, null),
    Icons.search_rounded: _I(CupertinoIcons.search, null),
    Icons.privacy_tip_outlined: _I(
      CupertinoIcons.hand_raised,
      Color(0xFF007AFF),
    ),
    Icons.people_outline_rounded: _I(
      CupertinoIcons.person_2,
      Color(0xFF5AC8FA),
    ),
    Icons.groups_outlined: _I(CupertinoIcons.person_3, Color(0xFF5AC8FA)),
    Icons.groups_rounded: _I(CupertinoIcons.person_3_fill, Color(0xFF5AC8FA)),
    Icons.mail_outline_rounded: _I(CupertinoIcons.mail, Color(0xFF007AFF)),
    Icons.email_outlined: _I(CupertinoIcons.mail, Color(0xFF007AFF)),
    Icons.email: _I(CupertinoIcons.mail_solid, Color(0xFF007AFF)),
    Icons.mark_email_unread: _I(CupertinoIcons.mail_solid, Color(0xFF007AFF)),
    Icons.local_shipping_outlined: _I(CupertinoIcons.cube, Color(0xFFA2845E)),
    Icons.insights_outlined: _I(CupertinoIcons.graph_square, Color(0xFFAF52DE)),
    Icons.insights_rounded: _I(
      CupertinoIcons.graph_square_fill,
      Color(0xFFAF52DE),
    ),
    Icons.flag_outlined: _I(CupertinoIcons.flag, Color(0xFFFF9500)),
    Icons.flag_rounded: _I(CupertinoIcons.flag_fill, Color(0xFFFF9500)),
    Icons.edit: _I(CupertinoIcons.pencil, Color(0xFFFF9500)),
    Icons.close: _I(CupertinoIcons.xmark, null),
    Icons.close_rounded: _I(CupertinoIcons.xmark, null),
    Icons.clear: _I(CupertinoIcons.xmark, null),
    Icons.check: _I(CupertinoIcons.checkmark, null),
    Icons.check_rounded: _I(CupertinoIcons.checkmark, null),
    Icons.category_outlined: _I(
      CupertinoIcons.square_grid_2x2,
      Color(0xFF5AC8FA),
    ),
    Icons.category: _I(CupertinoIcons.square_grid_2x2, Color(0xFF5AC8FA)),
    Icons.grid_view_outlined: _I(
      CupertinoIcons.square_grid_2x2,
      Color(0xFF5AC8FA),
    ),
    Icons.grid_view_rounded: _I(
      CupertinoIcons.square_grid_2x2_fill,
      Color(0xFF5AC8FA),
    ),
    Icons.badge_outlined: _I(
      CupertinoIcons.person_crop_rectangle,
      Color(0xFF007AFF),
    ),
    Icons.admin_panel_settings_outlined: _I(
      CupertinoIcons.shield,
      Color(0xFF007AFF),
    ),
    Icons.shield_outlined: _I(CupertinoIcons.shield, Color(0xFF007AFF)),
    Icons.title: _I(CupertinoIcons.textformat, null),
    Icons.settings_outlined: _I(CupertinoIcons.gear, Color(0xFF8E8E93)),
    Icons.sell_outlined: _I(CupertinoIcons.tag, Color(0xFFFF9500)),
    Icons.school_outlined: _I(CupertinoIcons.book, Color(0xFF007AFF)),
    Icons.schedule_outlined: _I(CupertinoIcons.clock, Color(0xFFFF9500)),
    Icons.save: _I(CupertinoIcons.floppy_disk, Color(0xFF007AFF)),
    Icons.remove_circle_outline_rounded: _I(
      CupertinoIcons.minus_circle,
      Color(0xFFFF3B30),
    ),
    Icons.price_change: _I(
      CupertinoIcons.money_dollar_circle,
      Color(0xFF34C759),
    ),
    Icons.person_off_outlined: _I(
      CupertinoIcons.person_crop_circle_badge_xmark,
      Color(0xFFFF3B30),
    ),
    Icons.pending_actions_outlined: _I(CupertinoIcons.clock, Color(0xFFFF9500)),
    Icons.pending_actions: _I(CupertinoIcons.clock, Color(0xFFFF9500)),
    Icons.manage_accounts_outlined: _I(
      CupertinoIcons.person_crop_circle,
      Color(0xFF007AFF),
    ),
    Icons.language_rounded: _I(CupertinoIcons.globe, Color(0xFF007AFF)),
    Icons.info_outline_rounded: _I(
      CupertinoIcons.info_circle,
      Color(0xFF007AFF),
    ),
    Icons.history: _I(CupertinoIcons.arrow_counterclockwise, null),
    Icons.help_outline_rounded: _I(
      CupertinoIcons.question_circle,
      Color(0xFF007AFF),
    ),
    Icons.dashboard_outlined: _I(CupertinoIcons.house, Color(0xFF007AFF)),
    Icons.dashboard_rounded: _I(CupertinoIcons.house_fill, Color(0xFF007AFF)),
    Icons.delete_outline_rounded: _I(CupertinoIcons.trash, Color(0xFFFF3B30)),
    Icons.cancel: _I(CupertinoIcons.xmark_circle_fill, Color(0xFFFF3B30)),
    Icons.calendar_today: _I(CupertinoIcons.calendar, Color(0xFFFF3B30)),
    Icons.block: _I(CupertinoIcons.nosign, Color(0xFFFF3B30)),
    Icons.alternate_email: _I(CupertinoIcons.at, Color(0xFF007AFF)),
    Icons.add_rounded: _I(CupertinoIcons.plus, null),
    Icons.add_photo_alternate: _I(CupertinoIcons.photo_on_rectangle, null),
    Icons.photo_camera_rounded: _I(CupertinoIcons.camera_fill, null),
    Icons.add_circle_outline_rounded: _I(CupertinoIcons.plus_circle, null),
  };

  @override
  Widget build(BuildContext context) {
    final mapped = icon == null ? null : _map[icon];
    Color? resolved = color;
    if (resolved == null && mapped?.color != null) {
      final inherited = IconTheme.of(context).color;
      final scheme = Theme.of(context).colorScheme;
      if (inherited == null ||
          inherited == scheme.onSurface ||
          inherited == scheme.onSurfaceVariant ||
          inherited == Colors.black) {
        resolved = mapped!.color;
      }
    }
    return m.Icon(
      mapped?.icon ?? icon,
      size: size,
      color: resolved,
      semanticLabel: semanticLabel,
    );
  }
}

class _I {
  const _I(this.icon, this.color);
  final IconData icon;
  final Color? color;
}
