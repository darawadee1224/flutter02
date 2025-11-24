import 'package:task_manager/task.dart';

class TaskManager {
  final List<Task> _tasks = [];
  final Map<String, Task> _taskMap = {};
  final Set<String> _taskIds = {};

  List<Task> get allTasks => List.unmodifiable(_tasks);
  List<Task> get pendingTasks => _tasks.where((task) => !task.isCompleted).toList();
  List<Task> get completedTasks => _tasks.where((task) => task.isCompleted).toList();

  bool addTask(Task task) {
    if (_taskIds.contains(task.id)) return false;
    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
    return true;
  }

  bool updateTask(String id, {String? title, String? description, DateTime? dueDate, bool? isCompleted}) {
    final task = _taskMap[id];
    if (task == null) return false;
    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
    return true;
  }

  Task? findTaskByTitle(String title) {
    try {
      return _tasks.firstWhere((task) => (task.title?.toLowerCase().contains(title.toLowerCase()) ?? false));
    } on StateError {
      return null;
    }
  }

  Task? findTaskById(String id) => _taskMap[id];

  bool removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) return false;
    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
    return true;
  }

  List<Task> getTasksDueWithin(int days) {
    final deadline = DateTime.now().add(Duration(days: days));
    return _tasks.where((task) {
      final due = task.dueDate;
      return due != null && due.isBefore(deadline) && !task.isCompleted;
    }).toList();
  }

  Map<String, int> getTaskStats() {
    return {
      'total': _tasks.length,
      'pending': pendingTasks.length,
      'completed': completedTasks.length,
      'overdue': _tasks.where((task) => task.isOverdue()).length,
    };
  }
}