import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../repositories/task_repositoty.dart';

enum TaskFilter { all, pending, completed }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;

  TaskProvider({required TaskRepository repository}) : _repository = repository;

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;


  TaskFilter get filter => _filter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasAnyTasks => _tasks.isNotEmpty;

  int get totalCount => _tasks.length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;


  List<Task> get visibleTasks {
    final query = _searchQuery.trim().toLowerCase();

    final result = _tasks.where((t) {
      final matchesFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !t.isCompleted,
        TaskFilter.completed => t.isCompleted,
      };
      final matchesSearch = t.title.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

    result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return result;
  }


  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _tasks = await _repository.getAll();
    } catch (e) {
      _errorMessage = 'Failed to load tasks. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTask(Task task) async {
    if (task.title.trim().isEmpty) {
      _errorMessage = 'Title cannot be empty.';
      notifyListeners();
      return false;
    }
    try {
      final saved = await _repository.add(
        task.copyWith(title: task.title.trim(), description: task.description.trim()),
      );
      _tasks.add(saved);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not add the task.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(Task task) async {
    if (task.id == null || task.title.trim().isEmpty) {
      _errorMessage = 'Invalid task data.';
      notifyListeners();
      return false;
    }
    try {
      final cleaned =
      task.copyWith(title: task.title.trim(), description: task.description.trim());
      await _repository.update(cleaned);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) _tasks[index] = cleaned;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not update the task.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    try {
      await _repository.delete(id);
      _tasks.removeWhere((t) => t.id == id);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not delete the task.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleStatus(Task task) {
    return updateTask(task.copyWith(isCompleted: !task.isCompleted));
  }


  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
  }
}