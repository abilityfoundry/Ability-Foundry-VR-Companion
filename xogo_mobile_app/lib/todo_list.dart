import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/custom_todolist_tile.dart';
import 'package:xogo_mobile_app/firestore_service.dart';
import 'package:xogo_mobile_app/game_data.dart';

class TodoList extends StatelessWidget {
  const TodoList({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildLocalTodoList(context);
    } else {
      return _buildFirestoreTodoList();
    }
  }

  Widget _buildLocalTodoList(BuildContext context) {
    return Consumer<GameData>(
      builder: (context, gameData, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Things left to do',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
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
                  : ListView.builder(
                      itemCount: gameData.todoList.length,
                      itemBuilder: (context, index) {
                        final item = gameData.todoList[index];
                        return Dismissible(
                          key: Key(item),
                          onDismissed: (direction) {
                            gameData.removeTodoItem(index);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$item dismissed'),
                              ),
                            );
                          },
                          background: Container(color: Colors.red),
                          child: ListTile(
                            title: Text(item),
                            trailing: IconButton(
                              icon: Icon(Icons.check),
                              onPressed: () {
                                gameData.completeTodoItem(index);
                              },
                            ),
                          ),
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
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Things left to do',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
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
            return ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index]['task'];
                final timestamp = tasks[index]['timestamp']; // Assuming there's a timestamp field

                return Dismissible(
                  key: Key(task),
                  onDismissed: (direction) {
                    firestoreService.deleteTask(tasks[index].id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$task dismissed'),
                      ),
                    );
                  },
                  background: Container(color: Colors.red),
                  child: CustomTodoListTile( // Replace with actual image path
                    foodText: task,
                    newTaskText: 'New Task',  // Replace with actual new task text or timestamp
                    eggsText: 'Eggs',  // Replace with actual eggs text
                    eggsQuantity: '2',  // Replace with actual eggs quantity
                    eggsDescription: 'Boiled',  // Replace with actual eggs description
                    pancakeText: 'Pancake',  // Replace with actual pancake text
                    pancakeQuantity: '3',  // Replace with actual pancake quantity
                    pancakeDescription: 'With syrup',  // Replace with actual pancake description  // Replace with actual image path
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
