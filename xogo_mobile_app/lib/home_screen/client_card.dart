import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/api/api_client.dart';
import 'package:xogo_mobile_app/api/avatar_view.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/api/models.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';
import 'package:xogo_mobile_app/home_screen/add_task_bottom_sheet.dart';
import 'package:xogo_mobile_app/home_screen/client_info_bottom_sheet.dart';

class ClientCard extends StatefulWidget {
  final LinkedPlayer player;

  const ClientCard({super.key, required this.player});

  @override
  _ClientCardState createState() => _ClientCardState();
}

class _ClientCardState extends State<ClientCard> {
  bool _isExpanded = false;
  bool _showCompletedTasks = false;

  bool _isLoading = true;
  String? _error;
  List<CareTask> _openTasks = [];
  List<CareTask> _doneTasks = [];
  Avatar? _avatar;

  @override
  void initState() {
    super.initState();
    _avatar = widget.player.avatar;
    CaretakerApi.instance.tasksChanged.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(ClientCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _avatar = widget.player.avatar;
  }

  @override
  void dispose() {
    CaretakerApi.instance.tasksChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final List<CareTask> open = await CaretakerApi.instance
          .listPlayerTasks(widget.player.playerId, done: false);
      final List<CareTask> done = _showCompletedTasks
          ? await CaretakerApi.instance
              .listPlayerTasks(widget.player.playerId, done: true)
          : <CareTask>[];
      if (!mounted) {
        return;
      }
      setState(() {
        _openTasks = open;
        _doneTasks = done;
        _error = null;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      _showLoadError(e.message);
    } catch (_) {
      _showLoadError('Check your internet connection, then try again.');
    }
  }

  void _showLoadError(String message) {
    if (mounted) {
      setState(() {
        _error = message;
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _showAddTask() async {
    final bool? created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) =>
          AddTaskBottomSheet(clientId: widget.player.playerId),
    );
    if (created == true) {
      await _load();
    }
  }

  void _showPlayerInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ClientInfoBottomSheet(
        player: widget.player,
        onAvatarChanged: (avatar) {
          if (mounted) {
            setState(() {
              _avatar = avatar;
            });
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color secondary = AaColors.secondaryLabel.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: AaColors.surface.resolveFrom(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _showPlayerInfo,
                      child: AvatarView(avatar: _avatar, radius: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.player.label,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AaColors.label.resolveFrom(context),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.all(8),
                      onPressed: _showAddTask,
                      child: Icon(CupertinoIcons.add_circled_solid,
                          size: 28, color: AaColors.accent.resolveFrom(context)),
                    ),
                  ],
                ),
              ),
              Container(height: 0.5, color: AaColors.separator.resolveFrom(context)),
              _buildTodoListHeader(secondary),
              _buildTasks(secondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasks(Color secondary) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20.0),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    final String? error = _error;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Text(error, style: TextStyle(color: secondary)),
      );
    }

    final int taskCount = _openTasks.length;
    final int displayCount =
        _isExpanded ? taskCount : (taskCount > 3 ? 3 : taskCount);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (taskCount == 0 && _doneTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text('No tasks', style: TextStyle(fontSize: 15, color: secondary)),
            ),
          for (final CareTask task in _openTasks.take(displayCount))
            _buildToDoItem(task),
          if (_showCompletedTasks && _doneTasks.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Completed Tasks',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondary),
              ),
            ),
            for (final CareTask task in _doneTasks) _buildToDoItem(task),
          ],
          if (taskCount > 3) _buildExpandButton(),
        ],
      ),
    );
  }

  Widget _buildTodoListHeader(Color secondary) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'To Do List',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondary),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(8),
            onPressed: _showOptionsBottomSheet,
            child: Icon(CupertinoIcons.ellipsis_circle, size: 22, color: AaColors.accent.resolveFrom(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildToDoItem(CareTask task) {
    final bool completed = task.isDone;
    final String notes = task.details ?? '';
    final Color label = AaColors.label.resolveFrom(context);
    final Color secondary = AaColors.secondaryLabel.resolveFrom(context);

    return InkWell(
      onTap: () => _toggleTaskCompletion(task),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              completed ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
              size: 24,
              color: completed ? AaColors.accent.resolveFrom(context) : secondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.text,
                    style: TextStyle(
                      fontSize: 17,
                      decoration: completed ? TextDecoration.lineThrough : null,
                      color: completed ? secondary : label,
                    ),
                  ),
                  if (notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        notes,
                        style: TextStyle(
                          fontSize: 15,
                          color: secondary,
                          decoration: completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleTaskCompletion(CareTask task) async {
    try {
      await CaretakerApi.instance.setTaskDone(task, !task.isDone);
    } on ApiException catch (e) {
      // 409 and 410 mean someone else changed it first; the reload shows what's true now.
      if (e.statusCode != 409 && e.statusCode != 410) {
        _showSnackBar(e.message);
      }
    } catch (_) {
      _showSnackBar('Check your internet connection, then try again.');
    }
    await _load();
  }

  void _showOptionsBottomSheet() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) {
        bool tempShowCompletedTasks = _showCompletedTasks;
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return CupertinoActionSheet(
              actions: [
                Material(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Display completed tasks',
                            style: TextStyle(fontSize: 17, color: AaColors.label.resolveFrom(sheetContext)),
                          ),
                        ),
                        CupertinoSwitch(
                          value: tempShowCompletedTasks,
                          activeTrackColor: AaColors.accent.resolveFrom(sheetContext),
                          onChanged: (value) {
                            setModalState(() {
                              tempShowCompletedTasks = value;
                            });
                            setState(() {
                              _showCompletedTasks = value;
                            });
                            _load();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                CupertinoActionSheetAction(
                  isDestructiveAction: true,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _confirmDeleteCompletedTasks();
                  },
                  child: const Text('Delete my completed tasks'),
                ),
              ],
              cancelButton: CupertinoActionSheetAction(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Cancel'),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCompletedTasks() {
    showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return CupertinoAlertDialog(
          title: const Text('Delete Completed Tasks'),
          content: const Text(
              "This deletes the completed tasks you created. A Player's own requests stay."),
          actions: [
            CupertinoDialogAction(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _deleteCompletedTasks();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteCompletedTasks() async {
    try {
      final List<CareTask> done = await CaretakerApi.instance
          .listPlayerTasks(widget.player.playerId, done: true);
      for (final CareTask task in done.where((task) => task.createdByMe)) {
        await CaretakerApi.instance.deleteTask(task);
      }
    } on ApiException catch (e) {
      _showSnackBar(e.message);
    } catch (_) {
      _showSnackBar('Check your internet connection, then try again.');
    }
    await _load();
  }

  Widget _buildExpandButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: CupertinoButton(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        onPressed: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Text(
          _isExpanded ? 'Collapse ⌃' : 'Expand ⌄',
          style: TextStyle(fontSize: 15, color: AaColors.accent.resolveFrom(context)),
        ),
      ),
    );
  }
}
