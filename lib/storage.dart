import 'dart:convert';
import 'dart:io';
import 'task.dart';

class TaskStorage {
  final String filePath;
  TaskStorage([this.filePath = 'tasks.json']);

  Future<bool> saveTasks(List<Task> tasks) async {
    try {
      final file = File(filePath);
      final jsonList = tasks.map((t) => t.toJson()).toList();
      final jsonString = JsonEncoder.withIndent('  ').convert(jsonList);
      await file.writeAsString(jsonString);
      return true;
    } catch (e) {
      print('Error saving tasks: $e');
      return false;
    }
  }

  Future<List<Task>> loadTasks() async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return [];
      final jsonString = await file.readAsString();
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((j) => Task.fromJson(j as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading tasks: $e');
      return [];
    }
  }

  Future<void> simulateNetworkDelay([int ms = 500]) => Future.delayed(Duration(milliseconds: ms));
}