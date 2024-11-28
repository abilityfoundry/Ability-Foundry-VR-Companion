import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/home_screen/add_task_bottom_sheet.dart';
import 'package:xogo_mobile_app/account/firestore_service.dart';
import 'package:xogo_mobile_app/home_screen/client_info_bottom_sheet.dart';

class ClientCard extends StatefulWidget {
  final String clientId;
  final String clientEmail;

  const ClientCard({Key? key, required this.clientId, required this.clientEmail})
      : super(key: key);

  @override
  _ClientCardState createState() => _ClientCardState();
}

class _ClientCardState extends State<ClientCard> {
  bool _isExpanded = false;
  bool _showCompletedTasks = false;

  final FirestoreService firestoreService = FirestoreService();

  String? avatarUrl;
  String? displayAvatarUrl; // For displaying the avatar with timestamp

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(1, 0, 1, 10),
      child: Container(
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
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('client_accounts')
              .doc(widget.clientId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Error: ${snapshot.error}'),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Loading...'),
              );
            }

            var data = snapshot.data!.data() as Map<String, dynamic>;
            String? dateOfBirth = data['date_of_birth'];
            String? gender = data['gender'];
            avatarUrl = data['avatar_url'];

            // Append timestamp to avatarUrl to force image refresh
            if (avatarUrl != null && avatarUrl!.isNotEmpty) {
              displayAvatarUrl = _appendTimestampToUrl(avatarUrl!);
            } else {
              displayAvatarUrl = null;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile section
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          // Show the ClientInfoBottomSheet for this client
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            builder: (context) => ClientInfoBottomSheet(
                              clientId: widget.clientId,
                            ),
                          );
                        },
                        child: CircleAvatar(
                          radius: 28,
                          backgroundImage: displayAvatarUrl != null &&
                                  displayAvatarUrl!.isNotEmpty
                              ? NetworkImage(displayAvatarUrl!)
                              : AssetImage('assets/images/profile.png')
                                  as ImageProvider,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.clientEmail,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Text(
                                  'Age ',
                                  style: TextStyle(color: Colors.black54),
                                ),
                                Text(
                                  _calculateAge(dateOfBirth) ?? 'N/A',
                                  style:
                                      const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const Text(
                                  '  |  Gender ',
                                  style: TextStyle(color: Colors.black54),
                                ),
                                Text(
                                  gender ?? 'N/A',
                                  style:
                                      const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle, color: xogoBlue),
                                  onPressed: () {
                                    // Show the AddTaskBottomSheet for this client
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20),
                                        ),
                                      ),
                                      builder: (context) => AddTaskBottomSheet(
                                        clientId: widget.clientId,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // TodoList section with Firestore Stream
                StreamBuilder<QuerySnapshot>(
                  stream: _getTaskStream(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    final tasks = snapshot.data?.docs ?? [];

                    if (tasks.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(9, 5, 9, 19),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTodoListHeader(),
                            const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text('No tasks'),
                            ),
                          ],
                        ),
                      );
                    }

                    // Separate incomplete and completed tasks
                    final incompleteTasks = tasks
                        .where((task) => !(task['completed'] ?? false))
                        .toList();
                    final completedTasks = tasks
                        .where((task) => (task['completed'] ?? false))
                        .toList();

                    int taskCount = incompleteTasks.length;
                    int displayCount =
                        _isExpanded ? taskCount : (taskCount > 3 ? 3 : taskCount);

                    List<Widget> taskWidgets = [];

                    // Display incomplete tasks
                    for (int i = 0; i < displayCount; i++) {
                      var taskData = incompleteTasks[i];
                      taskWidgets.add(_buildToDoItem(taskData));
                    }

                    // Display completed tasks if enabled
                    if (_showCompletedTasks && completedTasks.isNotEmpty) {
                      // Add a separator
                      taskWidgets.add(Divider());
                      taskWidgets.add(const Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 4),
                        child: Text(
                          'Completed Tasks',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ));
                      for (var taskData in completedTasks) {
                        taskWidgets.add(_buildToDoItem(taskData));
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(9, 5, 9, 19),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTodoListHeader(),
                          ...taskWidgets,
                          if (taskCount > 3) _buildExpandButton(),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Helper function to append timestamp to URL
  String _appendTimestampToUrl(String url) {
    String separator = url.contains('?') ? '&' : '?';
    return '$url${separator}ts=${DateTime.now().millisecondsSinceEpoch}';
  }

  // Modified method to get task stream based on _showCompletedTasks
  Stream<QuerySnapshot> _getTaskStream() {
    if (_showCompletedTasks) {
      // Show both incomplete and completed tasks
      return FirebaseFirestore.instance
          .collection('tasks')
          .where('uid', isEqualTo: widget.clientId)
          .orderBy('timestamp', descending: true)
          .snapshots();
    } else {
      // Show only incomplete tasks
      return FirebaseFirestore.instance
          .collection('tasks')
          .where('uid', isEqualTo: widget.clientId)
          .where('completed', isEqualTo: false)
          .orderBy('timestamp', descending: true)
          .snapshots();
    }
  }

  String? _calculateAge(String? dateOfBirth) {
    if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
      try {
        List<String> parts = dateOfBirth.split('/');
        int month = int.parse(parts[0]);
        int day = int.parse(parts[1]);
        int year = int.parse(parts[2]);

        DateTime birthDate = DateTime(year, month, day);
        DateTime today = DateTime.now();

        int age = today.year - birthDate.year;
        if (today.month < birthDate.month ||
            (today.month == birthDate.month && today.day < birthDate.day)) {
          age--;
        }
        return age.toString();
      } catch (e) {
        print('Error calculating age: $e');
        return 'N/A';
      }
    } else {
      return 'N/A';
    }
  }

  Widget _buildTodoListHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: cardHeader,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'To Do List',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            // Three-dot icon
            IconButton(
              icon: const Icon(Icons.more_horiz),
              onPressed: _showOptionsBottomSheet,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToDoItem(QueryDocumentSnapshot taskData) {
    String task = taskData['task'] ?? 'Unnamed Task';
    String notes = taskData['notes'] ?? '';
    bool completed = taskData['completed'] ?? false;
    String taskId = taskData.id;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _toggleTaskCompletion(taskId, completed),
            child: Icon(
              completed ? Icons.check_circle : Icons.circle_outlined,
              color: completed ? xogoBlue : null,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    decoration: completed ? TextDecoration.lineThrough : null,
                    color: completed ? Colors.black54 : null,
                  ),
                ),
                if (notes.isNotEmpty)
                  SizedBox(height: 4),
                if (notes.isNotEmpty)
                  Text(
                    notes,
                    style: TextStyle(
                      color: completed ? Colors.black54 : Colors.black,
                      decoration: completed ? TextDecoration.lineThrough : null,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleTaskCompletion(String taskId, bool currentStatus) async {
    try {
      await firestoreService.updateTaskCompletion(taskId, !currentStatus);
    } catch (e) {
      print('Error updating task: $e');
    }
  }

  void _showOptionsBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        bool tempShowCompletedTasks = _showCompletedTasks;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Display completed tasks switch
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      title: const Text(
                        'Display completed tasks',
                        style: TextStyle(fontSize: 16),
                      ),
                      trailing: Switch(
                        value: tempShowCompletedTasks,
                        onChanged: (value) {
                          setModalState(() {
                            tempShowCompletedTasks = value;
                          });
                          setState(() {
                            _showCompletedTasks = value;
                          });
                        },
                        activeColor: Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Delete all completed tasks option
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      title: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Delete all completed tasks',
                            style: TextStyle(fontSize: 16),
                          ),
                          Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        _confirmDeleteCompletedTasks();
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCompletedTasks() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Completed Tasks'),
          content: Text('Are you sure you want to delete all completed tasks?'),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: Text('Delete'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  await firestoreService
                      .deleteAllCompletedTasks(widget.clientId);
                } catch (e) {
                  print('Error deleting tasks: $e');
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildExpandButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0, bottom: 4.0),
      child: Align(
        alignment: Alignment.centerRight,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Text(
            _isExpanded ? 'Collapse ⌃' : 'Expand ⌄',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: xogoBlue,
            ),
          ),
        ),
      ),
    );
  }
}
