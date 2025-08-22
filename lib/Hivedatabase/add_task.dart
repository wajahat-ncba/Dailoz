
import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'model.dart';



class AddTaskDialog extends StatefulWidget {
  final VoidCallback onTaskAdded;

  AddTaskDialog({required this.onTaskAdded});

  @override
  _AddTaskDialogState createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  String title = '';
  String description = '';
  String selectedCategory = 'pending';

  void _addTask() {
    if (title.isNotEmpty) {
      final task = Task(
        title: title,
        description: description,
        createdAt: DateTime.now(),
        category: selectedCategory,
      );

      DatabaseHelper.addTask(task);
      widget.onTaskAdded();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add New Task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: InputDecoration(labelText: 'Task Title'),
            onChanged: (value) => setState(() => title = value),
          ),
          SizedBox(height: 10),
          TextField(
            decoration: InputDecoration(labelText: 'Description'),
            onChanged: (value) => setState(() => description = value),
          ),
          SizedBox(height: 10),
          DropdownButton<String>(
            value: selectedCategory,
            isExpanded: true,
            items: [
              DropdownMenuItem(value: 'pending', child: Text('Pending')),
              DropdownMenuItem(value: 'ongoing', child: Text('On Going')),
              DropdownMenuItem(value: 'completed', child: Text('Completed')),
              DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
            ],
            onChanged: (value) {
              setState(() {
                selectedCategory = value!;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _addTask,
          child: Text('Add Task'),
        ),
      ],
    );
  }
}