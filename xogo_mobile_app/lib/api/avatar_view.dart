import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/models.dart';

/// Shows an account's avatar: a built-in picture, its photo, or a placeholder.
class AvatarView extends StatelessWidget {
  const AvatarView({super.key, required this.avatar, required this.radius});

  final Avatar? avatar;
  final double radius;

  static const ImageProvider _placeholder = AssetImage('assets/images/profile.png');

  @override
  Widget build(BuildContext context) {
    final int? preset = avatar?.preset;
    if (preset != null) {
      return ClipOval(
        child: SvgPicture.asset(
          'assets/images/avatars/preset-$preset.svg',
          width: radius * 2,
          height: radius * 2,
        ),
      );
    }

    final String? photoUrl = avatar?.photoUrl;
    if (photoUrl == null) {
      return CircleAvatar(radius: radius, backgroundImage: _placeholder);
    }

    // A photo needs the same sign-in as any other request.
    return FutureBuilder<String?>(
      future: ApiClient.instance.idToken(),
      builder: (context, snapshot) {
        final String? token = snapshot.data;
        return CircleAvatar(
          radius: radius,
          backgroundImage: token == null
              ? _placeholder
              : NetworkImage(
                  '${ApiClient.baseUrl}$photoUrl',
                  headers: {'Authorization': 'Bearer $token'},
                ),
        );
      },
    );
  }
}
