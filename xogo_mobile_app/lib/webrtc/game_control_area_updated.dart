import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

/// The buttons the game asks for right now, as large buttons that are easy to
/// hit with one hand. The game names them and renames them as its screen
/// changes; the ones that act (Select, Hit) are filled, moves are tinted.
class GameControlAreaUpdated extends StatelessWidget {
  const GameControlAreaUpdated({super.key});

  static const Map<String, IconData> _icons = {
    'Last': CupertinoIcons.chevron_left,
    'Next': CupertinoIcons.chevron_right,
    'Select': CupertinoIcons.checkmark_alt,
    'Hit': CupertinoIcons.hand_raised,
    'Rain': CupertinoIcons.cloud_rain,
    'Start/Pause Cloud': CupertinoIcons.playpause,
  };

  // Keys that act rather than move; they are filled.
  static const Set<String> _actions = {'Select', 'Hit'};

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    final List<RemoteControl> controls = gameData.currentControls;
    if (controls.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double gap = 10;
          // Up to four in one row; five or more wrap three to a row.
          final int perRow = controls.length <= 4 ? controls.length : 3;
          final double width =
              (constraints.maxWidth - gap * (perRow - 1)) / perRow;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final RemoteControl control in controls)
                SizedBox(
                  width: width,
                  child: _ControlButton(
                    label: control.label,
                    icon: _icons[control.label] ??
                        _icons[control.key] ??
                        CupertinoIcons.circle,
                    filled: _actions.contains(control.key),
                    onPressed: () => tcpClient.sendControlCommand(
                        gameData.currentPlaying, control.key),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color accent = AaColors.accent.resolveFrom(context);
    final Color foreground = filled
        ? (CupertinoTheme.brightnessOf(context) == Brightness.dark
            ? AaColors.navy
            : Colors.white)
        : accent;
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      color: filled ? accent : AaColors.surface.resolveFrom(context),
      borderRadius: BorderRadius.circular(16),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: foreground),
          const SizedBox(height: 6),
          // A long name such as "Start/Pause Cloud" shrinks to fit rather than
          // being cut off.
          // The fixed height keeps a shrunk label's button as tall as the rest.
          SizedBox(
            height: 20,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: foreground),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
