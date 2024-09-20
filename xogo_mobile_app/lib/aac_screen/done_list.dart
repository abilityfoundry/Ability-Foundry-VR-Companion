import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/custom_todolist_tile.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/account/auth_page.dart';

class DoneList extends StatelessWidget {
  const DoneList({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Stack(
      children: [
        user == null ? _buildLocalTodoList(context) : _buildFirestoreTodoList(),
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
            child: gameData.completedTodoList.isEmpty
                ? const Center(
                    child: Text(
                      'No Completed Task!',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero, // Remove any default padding
                    itemCount: gameData.completedTodoList.length,
                    itemBuilder: (context, index) {
                      final taskData = gameData.completedTodoList[index];
                      final task = taskData['task'] ?? 'Unnamed Task';
                      final category = taskData['category'] ?? 'Not Categorized';
                      final notes = taskData['notes'] ?? 'No notes';
                      final creationTime = taskData['creationTime'] ?? 'N/A';

                      return CustomTodoListTile(
                        taskId: index.toString(),
                        taskCategory: category,
                        creationTime: creationTime,
                        tasks: task,
                        isCompleted: true, // Indicate that this task is completed
                        notes: notes,
                      );
                    },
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
              final completedTasks = tasks.where((task) {
                return task['completed'] == true; // Filter completed tasks
              }).toList();

              if (completedTasks.isEmpty) {
                return Center(
                  child: Text(
                    'No Completed Task!',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey,
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.zero, 
                itemCount: completedTasks.length,
                itemBuilder: (context, index) {
                  final taskData = completedTasks[index];
                  final task = taskData['task'] ?? 'Unnamed Task'; // Default value if 'task' is missing
                  final timestamp = taskData['timestamp'] as Timestamp; // Assuming the timestamp is a Firestore Timestamp object
                  DateTime dateTime = timestamp.toDate();
                  String formattedTime = DateFormat('MM/dd hh:mm a').format(dateTime);

                  // Check for 'category' and 'notes', provide default values if they don't exist
                  final category = taskData['category'] ?? 'Not Categorized';
                  final notes = taskData['notes'] ?? 'No notes';

                  return CustomTodoListTile(
                    firestoreService: firestoreService,
                    taskId: taskData.id,
                    taskCategory: category, // Use the category, default to 'Not Categorized'
                    creationTime: formattedTime, // Use the formatted creation time
                    tasks: task, // The task itself
                    notes: notes, // Use the notes, default to 'No notes'
                    isCompleted: true,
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