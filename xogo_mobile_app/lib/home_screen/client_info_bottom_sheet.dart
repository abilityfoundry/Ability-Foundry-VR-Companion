import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/avatar_view.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/home_screen/player_progress_screen.dart';

/// A linked Player's details. The API stores no birth date, gender or notes,
/// and a Player's name is theirs to change, so only the photo is editable here.
class ClientInfoBottomSheet extends StatefulWidget {
  final LinkedPlayer player;
  final ValueChanged<Avatar?>? onAvatarChanged;

  const ClientInfoBottomSheet({
    super.key,
    required this.player,
    this.onAvatarChanged,
  });

  @override
  _ClientInfoBottomSheetState createState() => _ClientInfoBottomSheetState();
}

class _ClientInfoBottomSheetState extends State<ClientInfoBottomSheet> {
  Avatar? _avatar;

  @override
  void initState() {
    super.initState();
    _avatar = widget.player.avatar;
  }

  Future<void> _changeAvatar() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile == null) {
      return;
    }

    try {
      final Avatar? updated = await CaretakerApi.instance.setPlayerAvatarPhoto(
        widget.player.playerId,
        await pickedFile.readAsBytes(),
      );
      widget.onAvatarChanged?.call(updated);
      if (mounted) {
        setState(() {
          _avatar = updated;
        });
      }
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Error uploading avatar. Please try again.'),
      ));
    }
  }

  String _lastPlayed() {
    final String? game = widget.player.lastGame;
    final DateTime? seen =
        DateTime.tryParse(widget.player.lastSeenAt ?? '')?.toLocal();
    if (game == null && seen == null) {
      return 'Not yet';
    }
    final String date = seen == null
        ? ''
        : '${seen.month}/${seen.day}/${seen.year}';
    return [if (game != null) game, if (date.isNotEmpty) date].join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _changeAvatar,
                  child: AvatarView(avatar: _avatar, radius: 40),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.player.label,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.player.email ?? '',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last played',
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Text(_lastPlayed(), style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  final NavigatorState navigator = Navigator.of(context);
                  navigator.pop();
                  navigator.push(CupertinoPageRoute(
                    builder: (context) =>
                        PlayerProgressScreen(player: widget.player),
                  ));
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: xogoBlue, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 16,
                    color: xogoBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: xogoBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Got it',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
