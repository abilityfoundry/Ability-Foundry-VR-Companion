import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:xogo_mobile_app/aac_screen/add_task_floating_button.dart';
import 'package:xogo_mobile_app/aac_screen/done_list.dart';
import 'package:xogo_mobile_app/aac_screen/todo_list.dart';

class TodoDoneTabs extends StatefulWidget {
  const TodoDoneTabs({super.key});

  @override
  _TodoDoneTabsState createState() => _TodoDoneTabsState();
}

class _TodoDoneTabsState extends State<TodoDoneTabs>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      // Wrap the entire widget in an Expanded widget
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            indicatorWeight: 4.0,
            labelStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            tabs: const [
              Tab(text: 'To Do'),
              Tab(text: 'Done'),
            ],
          ),
          Expanded(
            // Wrap TabBarView in Flexible instead of Expanded
            child: TabBarView(
              controller: _tabController,
              children: const [
                TodoList(),
                DoneList()
              ],
            ),
          ),
        ],
      ),
    );
  }
}