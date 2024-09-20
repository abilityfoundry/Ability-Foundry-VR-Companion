import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/add_task_floating_button.dart';
import 'package:xogo_mobile_app/aac_screen/custom_todolist_tile.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';
import 'package:xogo_mobile_app/game_data.dart';

class TodoList extends StatelessWidget {
  const TodoList({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Stack(
      children: [
        user == null ? _buildLocalTodoList(context) : _buildFirestoreTodoList(),
        Positioned(
          bottom: 16,
          left: MediaQuery.of(context).size.width / 2 -
              28, // Adjust the button position to the center
          child: const AddTaskFloatingButton(),
        ),
      ],
    );
  }

 Widget _buildLocalTodoList(BuildContext context) {
  return Consumer<GameData>(
    builder: (context, gameData, child) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: gameData.todoList.isEmpty
                ? Center(
                    child: Text(
                      'All tasks done!',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Padding( // Wrap ListView.builder with Padding
                    padding: EdgeInsets.zero, // Set padding to zero
                    child: ListView.builder(
                      padding: EdgeInsets.zero, // Remove any default padding
                      itemCount: gameData.todoList.length,
                      itemBuilder: (context, index) {
                        final taskData = gameData.todoList[index];
                        final task = taskData['task'] ?? 'Unnamed Task';
                        final category = taskData['category'] ?? 'Not Categorized';
                        final notes = taskData['notes'] ?? 'No notes';
                        final creationTime = taskData['creationTime'] ?? 'N/A';

                        return Dismissible(
                          key: Key(task),
                          onDismissed: (direction) {
                            gameData.removeTodoItem(index);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$task dismissed'),
                              ),
                            );
                          },
                          background: Container(color: Colors.red),
                          child: CustomTodoListTile(
                            taskId: index.toString(),
                            taskCategory: category,
                            creationTime: creationTime,
                            tasks: task,
                            isCompleted: false,
                            notes: notes,
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      );
    },
  );
}



  Widget _buildFirestoreTodoList() {
  final FirestoreService firestoreService = FirestoreService();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: StreamBuilder<QuerySnapshot>(
          stream: firestoreService.getTaskStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            final tasks = snapshot.data?.docs ?? [];
            final incompleteTasks = tasks.where((task) {
              return task['completed'] == false; // Filter incomplete tasks
            }).toList();

            if (incompleteTasks.isEmpty) {
              return Center(
                child: Text(
                  'All tasks done!',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.grey,
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.zero, // Remove default padding
              itemCount: incompleteTasks.length,
              itemBuilder: (context, index) {
                final taskData = incompleteTasks[index];
                final task = taskData['task'] ?? 'Unnamed Task'; // Default value if 'task' is missing
                final timestamp = taskData['timestamp'] as Timestamp; // Assuming the timestamp is a Firestore Timestamp object
                DateTime dateTime = timestamp.toDate();
                String formattedTime = DateFormat('MM/dd hh:mm a').format(dateTime);

                // Check for 'category' and 'notes', provide default values if they don't exist
                final category = taskData['category'] ?? 'Not Categorized';
                final notes = taskData['notes'] ?? 'No notes';

                return Dismissible(
                  key: Key(task),
                  onDismissed: (direction) {
                    firestoreService.completeTask(taskData.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$task dismissed'),
                      ),
                    );
                  },
                  background: Container(color: Colors.red),
                  child: CustomTodoListTile(
                    firestoreService: firestoreService,
                    taskId: taskData.id,
                    taskCategory: category, // Use the category, default to 'Not Categorized'
                    creationTime: formattedTime, // Use the formatted creation time
                    tasks: task, // The task itself
                    isCompleted: false,
                    notes: notes, // Use the notes, default to 'No notes'
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

}
