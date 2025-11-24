import 'dart:io';
import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

Future<void> main(List<String> args) async {
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Load existing tasks
  final loaded = await storage.loadTasks();
  for (var t in loaded) manager.addTask(t);

  print('Task Manager CLI');
  while (true) {
    print('\nMenu: (l)ist (a)dd (u)pdate (f)ind (r)emove (s)ave (o)load (q)uit');
    stdout.write('> ');
    final input = stdin.readLineSync()?.trim().toLowerCase();
    if (input == null) continue;
    if (input == 'q') break;

    if (input == 'l') {
      if (manager.allTasks.isEmpty) {
        print('No tasks.');
      } else {
        for (var t in manager.allTasks) print(t);
      }
    } else if (input == 'a') {
      final id = _nextId(manager);
      stdout.write('Title: ');
      final title = stdin.readLineSync()?.trim() ?? '';
      stdout.write('Description (optional): ');
      final desc = stdin.readLineSync()?.trim() ?? '';
      stdout.write('Due date (YYYY-MM-DD or empty): ');
      final dd = stdin.readLineSync()?.trim();
      DateTime? due;
      if (dd != null && dd.isNotEmpty) {
        try {
          due = DateTime.parse(dd);
        } catch (_) {
          print('Invalid date format, ignoring due date.');
        }
      }
      final task = Task(id: id, title: title, description: desc, dueDate: due);
      if (manager.addTask(task)) {
        print('Added: $task');
      } else {
        print('Failed to add task (duplicate id).');
      }
    } else if (input == 'u') {
      stdout.write('Task id to update: ');
      final id = stdin.readLineSync()?.trim();
      if (id == null || id.isEmpty) continue;
      final task = manager.findTaskById(id);
      if (task == null) {
        print('Task not found.');
        continue;
      }
      stdout.write('New title (leave empty to keep): ');
      final title = stdin.readLineSync();
      stdout.write('New description (leave empty to keep): ');
      final desc = stdin.readLineSync();
      stdout.write('New due (YYYY-MM-DD or empty to keep/remove): ');
      final dueInput = stdin.readLineSync()?.trim();
      DateTime? due;
      if (dueInput != null && dueInput.isNotEmpty) {
        try {
          due = DateTime.parse(dueInput);
        } catch (_) {
          print('Invalid date format, skipping due update.');
          due = task.dueDate;
        }
      } else {
        due = null;
      }
      stdout.write('Mark completed? (y/n, empty to keep): ');
      final comp = stdin.readLineSync()?.trim().toLowerCase();
      bool? isCompleted;
      if (comp == 'y') isCompleted = true;
      if (comp == 'n') isCompleted = false;

      manager.updateTask(id,
          title: title != null && title.trim().isNotEmpty ? title.trim() : null,
          description: desc != null && desc.trim().isNotEmpty ? desc.trim() : null,
          dueDate: dueInput != null ? due : null,
          isCompleted: isCompleted);
      print('Updated: ${manager.findTaskById(id)}');
    } else if (input == 'f') {
      stdout.write('Find by title keyword: ');
      final kw = stdin.readLineSync()?.trim() ?? '';
      final found = manager.findTaskByTitle(kw);
      if (found == null) print('No task found.');
      else print(found);
    } else if (input == 'r') {
      stdout.write('Task id to remove: ');
      final id = stdin.readLineSync()?.trim();
      if (id == null || id.isEmpty) continue;
      if (manager.removeTask(id)) print('Removed $id');
      else print('Not found.');
    } else if (input == 's') {
      final ok = await storage.saveTasks(manager.allTasks);
      print(ok ? 'Saved to ${storage.filePath}' : 'Save failed.');
    } else if (input == 'o') {
      final list = await storage.loadTasks();
      manager.allTasks.forEach((_) {}); // noop
      // clear current and reload
      for (var t in manager.allTasks.toList()) {
        manager.removeTask(t.id);
      }
      for (var t in list) manager.addTask(t);
      print('Loaded ${list.length} tasks.');
    } else {
      print('Unknown command.');
    }
  }
  print('Goodbye.');
}

String _nextId(TaskManager manager) {
  final existing = manager.allTasks.map((t) => int.tryParse(t.id)).where((v) => v != null).cast<int>().toList();
  final next = existing.isEmpty ? 1 : (existing.reduce((a, b) => a > b ? a : b) + 1);
  return next.toString();
}