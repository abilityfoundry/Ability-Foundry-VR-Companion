import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class BottomSheetMenu extends StatelessWidget {
  const BottomSheetMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    return CupertinoButton(
      child: const Icon(CupertinoIcons.bars, color: Colors.black,),
      onPressed: () {
        showCupertinoModalPopup<void>(
          context: context,
          builder: (BuildContext context) {
            return Container(
              height: 400,
              color: CupertinoColors.systemBackground.resolveFrom(context),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Material(
                      child: Text(
                        'Game Menu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 500,
                    height: 330,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildButton(
                            context: context,
                            text: 'Pause',
                            color: Color.fromARGB(255, 244, 177, 8),
                            onPressed: () {
                              tcpClient.sendPauseCommand();
                              Navigator.pop(context);
                            },
                          ),
                          _buildButton(
                            context: context,
                            text: 'Recenter',
                            color: Color.fromARGB(255, 29, 225, 29),
                            onPressed: () {
                              tcpClient.sendRecenterCommand();
                              Navigator.pop(context);
                            },
                          ),
                          _buildButton(
                            context: context,
                            text: 'Exit',
                            color: Color.fromARGB(255, 255, 50, 50),
                            onPressed: () {
                              tcpClient.sendExitCommand();
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildButton({
    required BuildContext context,
    required String text,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: SizedBox(
        width: double.infinity,
        child: CupertinoButton(
          color: color,
          onPressed: onPressed,
          child: Text(
            text,
            style: TextStyle(color: CupertinoColors.white, ),
          ),
        ),
      ),
    );
  }
}
