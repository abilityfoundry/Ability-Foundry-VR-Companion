import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class KeyboardIconButton extends StatelessWidget {
  const KeyboardIconButton({super.key });

  @override
  Widget build(BuildContext context) {
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    return IconButton(
      icon: Icon(Icons.keyboard),
      onPressed: () {
        Provider.of<GameData>(context, listen: false).toggleKeyboard(context, tcpClient);
      },
    );
  }
}
