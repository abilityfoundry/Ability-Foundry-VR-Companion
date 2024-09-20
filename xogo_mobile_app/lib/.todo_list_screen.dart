import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/add_task_floating_button.dart';
import 'package:xogo_mobile_app/aac_screen/todo_done_tabs.dart';
import 'package:xogo_mobile_app/.complete_todo_list.dart';
import 'package:xogo_mobile_app/customize_aac_selection_overlay.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/local_notification_service.dart';
import 'package:xogo_mobile_app/aac_screen/todo_list.dart';

class TodoListScreen extends StatelessWidget {
  TodoListScreen({super.key});
  final FirestoreService firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    TextEditingController _textController = TextEditingController();

    return Scaffold(
      body: Column( 
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                // Expanded(
                //   child: TextField(
                //     controller: _textController,
                //     decoration: InputDecoration(
                //       labelText: 'Add a new task',
                //     ),
                //   ),
                // ),
                // IconButton(
                //   icon: Icon(Icons.add),
                //   onPressed: () {
                //     if (_textController.text.isNotEmpty) {
                //       Provider.of<GameData>(context, listen: false)
                //           .addTodoItem(_textController.text);
                //       firestoreService.addTask('category', _textController.text,'notes');
                //       _textController.clear();
                //     }
                //   },
                // ),
                AddTaskFloatingButton(),
              ],
            ),
          ),
          TodoDoneTabs(),
          Expanded(
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(child: TodoList()),
                    Divider(thickness: 2, height: 40),
                    //Expanded(child: CompletedTodoList()),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: 
                    ElevatedButton(
                      onPressed: () => _showCustomizeAACSelection(context),
                      child: Text('Customize AAC Selection'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomizeAACSelection(BuildContext context) {
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => CustomizeAACSelectionOverlay(overlayEntry: overlayEntry!),
    );

    Overlay.of(context)!.insert(overlayEntry);
  }
}
