import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task_model.dart';

class TaskProvider with ChangeNotifier {
  List<TaskModel> _tasks = [];
  bool _isLoading = false;

  List<TaskModel> get tasks => _tasks;
  List<TaskModel> get completedTasks =>
      _tasks.where((task) => task.isCompleted).toList();
  List<TaskModel> get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).toList();
  bool get isLoading => _isLoading;

  TaskProvider() {
    _loadTasks();
    _addSampleTasks();
  }

  
  Future<void> _loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString('tasks');

      if (tasksJson != null) {
        final List<dynamic> tasksList = json.decode(tasksJson);
        _tasks = tasksList.map((json) => TaskModel.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }


  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = json.encode(_tasks.map((task) => task.toJson()).toList());
      await prefs.setString('tasks', tasksJson);
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }

  
  void _addSampleTasks() {
    if (_tasks.isEmpty) {
      _tasks = [
        TaskModel(
          title: 'Morning Workout',
          description: '30 minutes cardio and stretching',
          category: 'Health',
          dueDate: DateTime.now().add(const Duration(hours: 2)),
          priority: 3,
        ),
        TaskModel(
          title: 'Complete Project Report',
          description: 'Finish FYP 30% deliverable documentation',
          category: 'Work',
          dueDate: DateTime.now().add(const Duration(days: 1)),
          priority: 3,
        ),
        TaskModel(
          title: 'Team Meeting',
          description: 'Discuss project progress with team',
          category: 'Work',
          dueDate: DateTime.now().add(const Duration(hours: 5)),
          priority: 2,
        ),
        TaskModel(
          title: 'Read Research Papers',
          description: 'Review AI and NLP papers for literature review',
          category: 'Learning',
          priority: 2,
        ),
        TaskModel(
          title: 'Grocery Shopping',
          description: 'Buy vegetables, fruits, and essentials',
          category: 'Personal',
          priority: 1,
        ),
      ];
      _saveTasks();
      notifyListeners();
    }
  }

  
  Future<void> addTask(TaskModel task) async {
    _tasks.insert(0, task);
    await _saveTasks();
    notifyListeners();
  }

  
  Future<void> updateTask(TaskModel updatedTask) async {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      await _saveTasks();
      notifyListeners();
    }
  } 
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await _saveTasks();
    notifyListeners();
  }

  
  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
      await _saveTasks();
      notifyListeners();
    }
  }

  
  List<TaskModel> getTasksByCategory(String category) {
    return _tasks.where((task) => task.category == category).toList();
  }

  
  List<TaskModel> getTodaysTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      final taskDate = DateTime(
        task.dueDate!.year,
        task.dueDate!.month,
        task.dueDate!.day,
      );
      return taskDate == today;
    }).toList();
  }

  List<TaskModel> getUpcomingTasks() {
    final now = DateTime.now();
    return _tasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.isAfter(now) && !task.isCompleted;
    }).toList();
  }
}
