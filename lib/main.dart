import 'task.dart';
import 'task_manager.dart';

void main() async {
  final taskManager = TaskManager();

  // 1. เพิ่ม Task
  taskManager.addTask(Task(id: '1', title: 'Complete Dart Assignment', description: 'Complete all exercises', isCompleted: false));
  taskManager.addTask(Task(id: '2', title: 'Buy Groceries', description: 'Buy eggs and bread', isCompleted: false));
  
  // 2. แก้ไข Task
  taskManager.updateTask('1', 'Complete Dart Assignment', 'Complete exercises and review code', DateTime(2025, 12, 31));
  
  // 3. ค้นหา Task ตาม title
  Task? task = taskManager.findTaskByTitle('Dart');
  print('Found Task: ${task?.title}');
  
  // 4. ลบ Task
  taskManager.removeTask('2');
  
  // 5. บันทึก Task ลงไฟล์
  await taskManager.saveTasksToFile('tasks.json');
  
  // 6. โหลด Task จากไฟล์
  List<Task> tasks = await taskManager.loadTasksFromFile('tasks.json');
  tasks.forEach((task) {
    print('Loaded Task: ${task.title}');
  });
}
