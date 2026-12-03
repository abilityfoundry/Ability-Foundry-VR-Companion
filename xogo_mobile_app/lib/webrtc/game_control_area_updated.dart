import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

/// The current game's controls, as large buttons that are easy to hit with one
/// hand. The game names its controls; the one that acts (confirm, hit, rain) is
/// filled, moves are tinted.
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

  static const Set<String> _actions = {'Select', 'Hit', 'Rain'};

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    final int gameIndex = gameData.games.indexOf(gameData.currentPlaying);
    if (gameIndex < 0 || gameIndex >= gameData.controls.length) {
      return const SizedBox.shrink();
    }
    final List<String> controls = gameData.controls[gameIndex];
    if (controls.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double gap = 10;
          final int perRow = controls.length >= 3 ? 3 : controls.length;
          final double width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final String control in controls)
                SizedBox(
                  width: width,
                  child: _ControlButton(
                    label: control,
                    icon: _icons[control] ?? CupertinoIcons.circle,
                    filled: _actions.contains(control),
                    onPressed: () => tcpClient.sendControlCommand(gameData.currentPlaying, control),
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
        ? (CupertinoTheme.brightnessOf(context) == Brightness.dark ? AaColors.navy : Colors.white)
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
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: foreground),
          ),
        ],
      ),
    );
  }
}
