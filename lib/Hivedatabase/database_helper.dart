
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'model.dart';


class DatabaseHelper {
  static const String _taskBoxName = 'tasks';
  static Box<Task>? _taskBox;

  // Initialize Hive database
  static Future<void> initializeDatabase() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }

    // Open boxes
    _taskBox = await Hive.openBox<Task>(_taskBoxName);
  }

  // Get task box
  static Box<Task> get taskBox {
    if (_taskBox == null) {
      throw Exception('Database not initialized. Call initializeDatabase() first.');
    }
    return _taskBox!;
  }

  // Add a new task
  static Future<void> addTask(Task task) async {
    await taskBox.add(task);
  }

  // Get all tasks
  static List<Task> getAllTasks() {
    return taskBox.values.toList();
  }

  // Get tasks by category
  static List<Task> getTasksByCategory(String category) {
    return taskBox.values.where((task) => task.category == category).toList();
  }

  // Get task count by category
  static int getTaskCountByCategory(String category) {
    return getTasksByCategory(category).length;
  }

  // Update task
  static Future<void> updateTask(Task task) async {
    await task.save();
  }

  // Delete task
  static Future<void> deleteTask(Task task) async {
    await task.delete();
  }

  // Update task category
  static Future<void> updateTaskCategory(Task task, String newCategory) async {
    task.category = newCategory;
    await task.save();
  }

  // Clear all tasks (for testing purposes)
  static Future<void> clearAllTasks() async {
    await taskBox.clear();
  }

  // Close database
  static Future<void> closeDatabase() async {
    await _taskBox?.close();
  }
}
