import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/add_task_floating_button.dart';
import 'package:xogo_mobile_app/aac_screen/todo_done_tabs.dart';
import 'package:xogo_mobile_app/complete_todo_list.dart';
import 'package:xogo_mobile_app/customize_aac_selection_overlay.dart';
import 'package:xogo_mobile_app/firestore_service.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/local_notification_service.dart';
import 'package:xogo_mobile_app/aac_screen/todo_list.dart';

class AACScreen extends StatelessWidget {
  AACScreen({super.key});
  final FirestoreService firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TodoDoneTabs(),
        ],
      ),
    );
  }
}
