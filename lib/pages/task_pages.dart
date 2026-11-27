import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  static final DateFormat _timestampFormat =
      DateFormat('MMM d, y · h:mm a');

  Box? _box;
  String _content = '';

  void _saveAndClose(BuildContext dialogContext) {
    final trimmed = _content.trim();
    if (trimmed.isNotEmpty && _box != null) {
      final task = Task(
        todo: trimmed,
        timestamp: DateTime.now(),
        done: false,
      );
      _box!.add(task.toMap());
      setState(() {
        _content = '';
      });
    }
    Navigator.pop(dialogContext);
  }

  Future<void> _showAddTaskDialog() async {
    _content = '';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add a Todo'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter your task...',
            ),
            onChanged: (value) {
              setState(() {
                _content = value;
              });
            },
            onSubmitted: (_) => _saveAndClose(dialogContext),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => _saveAndClose(dialogContext),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _confirmDeleteTask(Task task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task?'),
          content: Text('Remove "${task.todo}" from your daily planner?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    return shouldDelete ?? false;
  }

  Widget _buildTodoList(Box box) {
    final tasks = box.values.toList();

    if (tasks.isEmpty) {
      return const Center(
        child: Text('No tasks yet. Tap + to add one.'),
      );
    }

    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final rawItem = tasks[index];
        final task = rawItem is Map
            ? Task.fromMap(rawItem)
            : Task(
                todo: rawItem.toString(),
                timestamp: DateTime.now(),
                done: false,
              );

        return ListTile(
          title: Text(task.todo),
          subtitle: Text(_timestampFormat.format(task.timestamp)),
          trailing: Icon(
            task.done ? Icons.check_box_outlined : Icons.check_box_outline_blank,
            color: task.done ? Colors.green : null,
          ),
          onTap: () {
            task.done = !task.done;
            box.putAt(index, task.toMap());
            setState(() {});
          },
          onLongPress: () async {
            final confirmed = await _confirmDeleteTask(task);
            if (!confirmed || !mounted) return;
            box.deleteAt(index);
            setState(() {});
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Planner'),
      ),
      body: FutureBuilder<Box>(
        future: Hive.openBox('tasks'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text('Error opening tasks: ${snapshot.error ?? ''}'),
            );
          }

          _box = snapshot.data;
          return _buildTodoList(_box!);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        tooltip: 'Add Todo',
        child: const Icon(Icons.add),
      ),
    );
  }
}