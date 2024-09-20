import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';

class CustomTodoListTile extends StatelessWidget {
  final String taskCategory;
  final String creationTime;
  final String tasks;
  final String notes;
  final bool isCompleted;
  final String taskId; // Task ID to track the task
  final FirestoreService? firestoreService; // Make Firestore service optional

  const CustomTodoListTile({
    super.key,
    required this.taskCategory,
    required this.creationTime,
    required this.tasks,
    required this.notes,
    required this.isCompleted,
    required this.taskId, // Include task ID
    this.firestoreService, // Make Firestore service optional
  });

  @override
  Widget build(BuildContext context) {
    // Determine the icon based on the taskCategory
    IconData categoryIcon;
    switch (taskCategory) {
      case 'Food and Drink':
        categoryIcon = Icons.fastfood;
        break;
      case 'Personal Care':
        categoryIcon = Icons.sanitizer;
        break;
      default:
        categoryIcon = Icons.category; // Default icon if the category doesn't match
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title line with gray background
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.grey[200], // Light gray color
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(categoryIcon, size: 20, color: Colors.grey),
                      SizedBox(width: 8),
                      Text(
                        taskCategory,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    creationTime,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16), // Add spacing between rows
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16.0), // Add left padding
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tasks,
                        style: TextStyle(
                          fontSize: 16, // Larger font size for the tasks
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        notes,
                        style: TextStyle(
                          fontSize: 14, // Smaller font size for the notes
                          color: Colors.black,
                          decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 16.0), // Add right padding
                  child: GestureDetector(
                    onTap: () {
                      if (!isCompleted) {
                        // Transfer task to completed list in GameData
                        Provider.of<GameData>(context, listen: false).completeTodoItem(int.parse(taskId));

                        // If Firestore service is available, complete the task in Firestore as well
                        if (firestoreService != null) {
                          firestoreService!.completeTask(taskId);
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$tasks marked as completed'),
                          ),
                        );
                      }
                    },
                    child: Icon(
                      isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 28,
                      color: isCompleted ? Colors.blue : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16), // Add spacing at the bottom
          ],
        ),
      ),
    );
  }
}
