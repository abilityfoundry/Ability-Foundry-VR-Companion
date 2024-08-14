import 'package:flutter/material.dart';

class CustomTodoListTile extends StatelessWidget {
  final String foodText;
  final String newTaskText;
  final String eggsText;
  final String eggsQuantity;
  final String eggsDescription;
  final String pancakeText;
  final String pancakeQuantity;
  final String pancakeDescription;

  const CustomTodoListTile({
    Key? key,
    required this.foodText,
    required this.newTaskText,
    required this.eggsText,
    required this.eggsQuantity,
    required this.eggsDescription,
    required this.pancakeText,
    required this.pancakeQuantity,
    required this.pancakeDescription,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.restaurant_menu, size: 20, color: Colors.grey),
                SizedBox(width: 8),
                Text(foodText),
                Spacer(),
                Text(newTaskText),
                SizedBox(width: 4),
              ],
            ),
            SizedBox(height: 16), // Add spacing between rows
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(eggsText),
                        SizedBox(width: 8),
                        Text(eggsQuantity),
                        SizedBox(width: 14),
                        Text(eggsDescription),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(pancakeText),
                        SizedBox(width: 6),
                        Text(pancakeQuantity),
                        SizedBox(width: 12),
                        Text(pancakeDescription),
                      ],
                    ),
                  ],
                ),
                SizedBox(width: 16),
                Icon(Icons.check_circle_outline, size: 28, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
