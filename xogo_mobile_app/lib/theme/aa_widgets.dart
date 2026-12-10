import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

/// The building blocks every screen is made of, so screens look alike and a
/// change of style happens here once.

/// A screen with an iOS large title that shrinks into the bar as it scrolls,
/// or, with [largeTitle] off, a standard bar for screens that need the room.
class AaPage extends StatelessWidget {
  const AaPage({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.trailing,
    this.onRefresh,
    this.largeTitle = true,
  });

  final String title;
  final bool largeTitle;
  final List<Widget> children;
  final Widget? leading;
  final Widget? trailing;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Color canvas = AaColors.canvas.resolveFrom(context);
    return Scaffold(
      backgroundColor: canvas,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        slivers: [
          if (largeTitle)
            CupertinoSliverNavigationBar(
              largeTitle: Text(title),
              leading: leading,
              trailing: trailing,
              backgroundColor: canvas.withValues(alpha: 0.92),
              border: null,
            )
          else
            PinnedHeaderSliver(
              child: CupertinoNavigationBar(
                middle: Text(title),
                leading: leading,
                trailing: trailing,
                backgroundColor: canvas.withValues(alpha: 0.92),
                border: null,
              ),
            ),
          if (onRefresh != null)
            CupertinoSliverRefreshControl(onRefresh: onRefresh),
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
              sliver: SliverList(delegate: SliverChildListDelegate(children)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded group of rows on the canvas, with an optional caption above.
class AaSection extends StatelessWidget {
  const AaSection(
      {super.key, this.header, required this.children, this.footer});

  final String? header;
  final String? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [];
    for (int i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Container(
              height: 0.5, color: AaColors.separator.resolveFrom(context)),
        ));
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(
                header!,
                style: TextStyle(
                    fontSize: 13,
                    color: AaColors.secondaryLabel.resolveFrom(context)),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Material(
              color: AaColors.surface.resolveFrom(context),
              child: Column(children: rows),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                footer!,
                style: TextStyle(
                    fontSize: 13,
                    color: AaColors.secondaryLabel.resolveFrom(context)),
              ),
            ),
        ],
      ),
    );
  }
}

/// One row in a section: an optional icon or picture, a title, a subtitle, and
/// something at the end. Tappable rows show a chevron.
class AaRow extends StatelessWidget {
  const AaRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.subtitleColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = destructive
        ? AaColors.danger.resolveFrom(context)
        : AaColors.label.resolveFrom(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(fontSize: 17, color: titleColor)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 14,
                            color: subtitleColor ??
                                AaColors.secondaryLabel.resolveFrom(context),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
              if (onTap != null && trailing == null && !destructive)
                Icon(CupertinoIcons.chevron_right,
                    size: 16,
                    color: AaColors.secondaryLabel.resolveFrom(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small rounded square holding an icon, at the start of a row.
class AaIconTile extends StatelessWidget {
  const AaIconTile(this.icon, {super.key, this.color, this.size = 32});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color tint = color ?? AaColors.accent.resolveFrom(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AaColors.accentTint.resolveFrom(context),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(icon, size: size * 0.6, color: tint),
    );
  }
}

/// A full-width button: filled for the screen's main action, tinted otherwise.
class AaButton extends StatelessWidget {
  const AaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color accent = AaColors.accent.resolveFrom(context);
    final Color background =
        filled ? accent : AaColors.accentTint.resolveFrom(context);
    final Color foreground = filled
        ? (CupertinoTheme.brightnessOf(context) == Brightness.dark
            ? AaColors.navy
            : Colors.white)
        : accent;
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        color: background,
        borderRadius: BorderRadius.circular(14),
        padding: const EdgeInsets.symmetric(vertical: 15),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 8)
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A coloured dot for a connection state.
class AaStatusDot extends StatelessWidget {
  const AaStatusDot(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

/// A centred message for an empty or signed-out screen, with one action.
class AaEmptyState extends StatelessWidget {
  const AaEmptyState({
    super.key,
    required this.message,
    this.image,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final Widget? image;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (image != null) ...[image!, const SizedBox(height: 16)],
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 17,
                color: AaColors.secondaryLabel.resolveFrom(context)),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            AaButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// An iOS sheet listing [items] with a check by [selected]. Tapping another
/// item closes the sheet and calls [onPick] with it.
Future<void> showAaPickerSheet({
  required BuildContext context,
  required List<String> items,
  required String selected,
  required ValueChanged<String> onPick,
  String? selectedNote,
}) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (sheetContext) {
      final double maxHeight = MediaQuery.of(sheetContext).size.height * 0.6;
      return SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: maxHeight),
          margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          decoration: BoxDecoration(
            color: AaColors.canvas.resolveFrom(sheetContext),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AaColors.separator.resolveFrom(sheetContext),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 8),
                  child: AaSection(
                    children: [
                      for (final String item in items)
                        AaRow(
                          title: item,
                          subtitle: item == selected ? selectedNote : null,
                          trailing: item == selected
                              ? Icon(CupertinoIcons.checkmark_alt,
                                  color:
                                      AaColors.accent.resolveFrom(sheetContext))
                              : const SizedBox.shrink(),
                          onTap: item == selected
                              ? null
                              : () {
                                  Navigator.of(sheetContext).pop();
                                  onPick(item);
                                },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// A small tinted capsule button, for a row's own action.
class AaPillButton extends StatelessWidget {
  const AaPillButton(
      {super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color accent = AaColors.accent.resolveFrom(context);
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      minimumSize: const Size(44, 32),
      color: AaColors.accentTint.resolveFrom(context),
      borderRadius: BorderRadius.circular(16),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: accent),
            const SizedBox(width: 6)
          ],
          Text(label,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: accent)),
        ],
      ),
    );
  }
}

/// The Ability Arcade logo: navy lettering in light mode, white in dark mode.
class AaLogo extends StatelessWidget {
  const AaLogo({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final bool dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return Image.asset(
      dark ? 'assets/images/ability_arcade_logo_light.png' : 'assets/images/ability_arcade_logo.png',
      height: height,
    );
  }
}
