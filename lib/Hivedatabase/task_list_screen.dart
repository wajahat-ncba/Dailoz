import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'model.dart';

class TaskListScreen extends StatefulWidget {
  final String category;
  final String categoryTitle;
  final VoidCallback onTaskUpdated;

  TaskListScreen({
    required this.category,
    required this.categoryTitle,
    required this.onTaskUpdated,
  });

  @override
  _TaskListScreenState createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  List<Task> getTasks() {
    return DatabaseHelper.getTasksByCategory(widget.category);
  }

  void _deleteTask(Task task) {
    DatabaseHelper.deleteTask(task);
    widget.onTaskUpdated();
    setState(() {});
  }

  void _updateTaskCategory(Task task, String newCategory) {
    DatabaseHelper.updateTaskCategory(task, newCategory);
    widget.onTaskUpdated();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tasks = getTasks();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryTitle),
        backgroundColor: Color(0xFF4299E1),
        foregroundColor: Colors.white,
      ),
      body: tasks.isEmpty
          ? Center(
        child: Text(
          'No tasks in this category',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Card(
            margin: EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                task.title,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description.isNotEmpty)
                    Text(task.description),
                  SizedBox(height: 5),
                  Text(
                    'Created: ${task.createdAt.day}/${task.createdAt.month}/${task.createdAt.year}',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'delete') {
                    _deleteTask(task);
                  } else {
                    _updateTaskCategory(task, value);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'pending', child: Text('Move to Pending')),
                  PopupMenuItem(value: 'ongoing', child: Text('Move to On Going')),
                  PopupMenuItem(value: 'completed', child: Text('Move to Completed')),
                  PopupMenuItem(value: 'cancelled', child: Text('Move to Cancelled')),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
