import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';

class TodoListCard extends StatelessWidget {
  final FirestoreService firestoreService = FirestoreService();
  final Function onItemTapped;

  TodoListCard({Key? key, required this.onItemTapped}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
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
          return task['completed'] == false;
        }).toList();

        if (incompleteTasks.isEmpty) {
          return _buildEmptyTodoListCard();
        }

        final latestTaskData = incompleteTasks.first;
        final latestTask = latestTaskData['task'] ?? 'Unnamed Task';
        final latestNotes = latestTaskData['notes'] ?? 'No notes';

        return _buildTodoListCardWithData(latestTask, latestNotes);
      },
    );
  }

  Widget _buildTodoListCardWithData(String task, String notes) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with full background color
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 251, 251, 241),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                'To Do List',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          // Display latest task and notes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  notes,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Divider(),
          // Reuse the "See All" button
          _buildSeeAllButton(),
        ],
      ),
    );
  }

  Widget _buildEmptyTodoListCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header with full background color
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 251, 251, 241),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                'To Do List',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          // Display message when all tasks are done
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Text(
              'All tasks done!',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey,
              ),
            ),
          ),
          Divider(),
          // Reuse the "See All" button
          _buildSeeAllButton(),
        ],
      ),
    );
  }

  // Local widget for the "See All" button
  Widget _buildSeeAllButton() {
  return GestureDetector(
    onTap: () => onItemTapped(2), // Call the function on row tap
    child: Container(
      width: double.infinity, // Ensure the container takes the full width
      color: Colors.transparent, // Optional: Add a transparent background to detect taps
      padding: const EdgeInsets.symmetric(vertical: 11.0),
      child: Center(
        child: Text(
          'See All',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    ),
  );
}

}
