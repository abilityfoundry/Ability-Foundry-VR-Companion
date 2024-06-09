import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class TodoList extends StatelessWidget {
  const TodoList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameData>(
      builder: (context, gameData, child) {
        return ListView.builder(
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
        );
      },
    );
  }
}
