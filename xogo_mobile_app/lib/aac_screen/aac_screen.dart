import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/aac_screen/aac_top_bar.dart';
import 'package:xogo_mobile_app/aac_screen/todo_done_tabs.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class AACScreen extends StatelessWidget {
  AACScreen({super.key, required this.tcpClient, required this.onItemTapped,});
  final TcpClientHelper tcpClient;
  final FirestoreService firestoreService = FirestoreService();
  final Function(int) onItemTapped;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
        AACTopBar(tcpClient: tcpClient,onItemTapped: onItemTapped,),
        const TodoDoneTabs(),
        ],
      ),
    );
  }
}
