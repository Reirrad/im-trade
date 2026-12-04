import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:im_trade/theme/app_theme.dart';

/// Drop in replacement for [DropdownButtonFormField].
///
/// The field keeps the same label, prefix icon and border as before, but the
/// list opens as a rounded card directly BELOW the field (it flips above only
/// when there is no room underneath) instead of covering the field. The chosen
/// row is tinted and gets a check mark, rows are separated by hairlines and the
/// chevron flips while the menu is open.
class AppDropdownFormField<T> extends StatefulWidget {
  const AppDropdownFormField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.decoration = const InputDecoration(),
    this.hint,
    this.isExpanded = true,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final InputDecoration decoration;
  final Widget? hint;
  final bool isExpanded;

  @override
  State<AppDropdownFormField<T>> createState() =>
      _AppDropdownFormFieldState<T>();
}

class _AppDropdownFormFieldState<T> extends State<AppDropdownFormField<T>> {
  static const double _rowHeight = 46;
  static const int _maxVisibleRows = 5;

  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;

  bool get _isOpen => _entry != null;

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() {});
  }

  void _select(T? value) {
    _close();
    widget.onChanged?.call(value);
  }

  void _open() {
    FocusManager.instance.primaryFocus?.unfocus();
    final box = context.findRenderObject() as RenderBox;
    final size = box.size;
    final topLeft = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final menuHeight =
        (widget.items.length < _maxVisibleRows
            ? widget.items.length
            : _maxVisibleRows) *
        _rowHeight;
    final spaceBelow =
        screenHeight - keyboard - (topLeft.dy + size.height) - 16;
    final spaceAbove = topLeft.dy - 16;
    final openAbove = spaceBelow < menuHeight && spaceAbove > spaceBelow;

    _entry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: openAbove
                  ? Alignment.topLeft
                  : Alignment.bottomLeft,
              followerAnchor: openAbove
                  ? Alignment.bottomLeft
                  : Alignment.topLeft,
              offset: Offset(0, openAbove ? -6 : 6),
              child: SizedBox(
                width: size.width,
                child: _buildMenu(openAbove, menuHeight),
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context).insert(_entry!);
    setState(() {});
  }

  Widget _buildMenu(bool openAbove, double menuHeight) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.scale(
            scale: 0.96 + 0.04 * t,
            alignment: openAbove ? Alignment.bottomCenter : Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(width: 0.6, color: AppTheme.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: AppTheme.surface,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: menuHeight + 1),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: widget.items.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 0.6, thickness: 0.6, indent: 16),
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final selected = item.value == widget.value;
                return InkWell(
                  onTap: item.enabled ? () => _select(item.value) : null,
                  child: Container(
                    height: _rowHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: selected ? AppTheme.blueSoft : null,
                    child: Row(
                      children: [
                        Expanded(
                          child: DefaultTextStyle.merge(
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: item.enabled
                                  ? AppTheme.textPrimary
                                  : AppTheme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            child: item.child,
                          ),
                        ),
                        if (selected)
                          const Icon(
                            CupertinoIcons.checkmark,
                            size: 16,
                            color: AppTheme.kpmMaroon,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DropdownMenuItem<T>? selected;
    for (final item in widget.items) {
      if (item.value == widget.value) {
        selected = item;
        break;
      }
    }
    final enabled = widget.onChanged != null;
    final Widget content;
    if (selected != null) {
      content = DefaultTextStyle.merge(
        style: TextStyle(
          fontSize: 16,
          color: enabled ? AppTheme.textPrimary : AppTheme.textSecondary,
        ),
        overflow: TextOverflow.ellipsis,
        child: selected.child,
      );
    } else if (widget.hint != null) {
      content = DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 16, color: Color(0xFF9B9089)),
        overflow: TextOverflow.ellipsis,
        child: widget.hint!,
      );
    } else {
      content = const SizedBox(height: 22);
    }

    return CompositedTransformTarget(
      link: _link,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? _toggle : null,
        child: InputDecorator(
          isEmpty: selected == null && widget.hint == null,
          isFocused: _isOpen,
          decoration: widget.decoration.copyWith(
            enabled: enabled,
            suffixIcon: Icon(
              _isOpen ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
              size: 16,
              color: AppTheme.textSecondary,
            ),
          ),
          child: Align(alignment: Alignment.centerLeft, child: content),
        ),
      ),
    );
  }
}
