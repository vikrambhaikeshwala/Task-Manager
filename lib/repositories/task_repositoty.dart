import '../data/database_helper.dart';
import '../models/task.dart';


abstract class TaskRepository {
  Future<List<Task>> getAll();
  Future<Task> add(Task task); // returns the task with its new id
  Future<void> update(Task task);
  Future<void> delete(int id);
}

class SqliteTaskRepository implements TaskRepository {
  final DatabaseHelper _db;
  SqliteTaskRepository([DatabaseHelper? db]) : _db = db ?? DatabaseHelper.instance;

  @override
  Future<List<Task>> getAll() => _db.getAllTasks();

  @override
  Future<Task> add(Task task) async {
    final id = await _db.insertTask(task);
    return task.copyWith(id: id);
  }

  @override
  Future<void> update(Task task) async {
    await _db.updateTask(task);
  }

  @override
  Future<void> delete(int id) async {
    await _db.deleteTask(id);
  }
}