import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

/// The game menu: pause, recenter, exit, as an iOS action sheet.
class BottomSheetMenu extends StatelessWidget {
  const BottomSheetMenu({super.key});

  static void show(BuildContext context) {
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return CupertinoActionSheet(
          title: const Text('Game Menu'),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                tcpClient.sendPauseCommand();
                Navigator.pop(sheetContext);
              },
              child: const Text('Pause'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                tcpClient.sendRecenterCommand();
                Navigator.pop(sheetContext);
              },
              child: const Text('Recenter'),
            ),
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                tcpClient.sendExitCommand();
                Navigator.pop(sheetContext);
              },
              child: const Text('Exit'),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(sheetContext),
            child: const Text('Cancel'),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _VideoOverlayButton(
      icon: CupertinoIcons.ellipsis,
      onPressed: () => show(context),
    );
  }
}

/// A round, dimmed button drawn over the live video.
class _VideoOverlayButton extends StatelessWidget {
  const _VideoOverlayButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(36, 36),
      onPressed: onPressed,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0x66000000),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: const Color(0xFFFFFFFF)),
      ),
    );
  }
}

/// The same overlay style, for the keyboard button.
class VideoOverlayButton extends _VideoOverlayButton {
  const VideoOverlayButton({required super.icon, required super.onPressed});
}
