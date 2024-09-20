import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class CompletedTodoList extends StatelessWidget {
  const CompletedTodoList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameData>(
      builder: (context, gameData, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Completed Tasks',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: gameData.completedTodoList.isEmpty
                  ? Center(
                      child: Text(
                        'No completed tasks',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: gameData.completedTodoList.length,
                      itemBuilder: (context, index) {
                        final item = gameData.completedTodoList[index];
                        return Dismissible(
                          key: Key(item),
                          onDismissed: (direction) {
                            gameData.removeCompletedTodoItem(index);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$item removed from completed tasks'),
                              ),
                            );
                          },
                          background: Container(color: Colors.red),
                          child: ListTile(
                            title: Text(item),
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
}
