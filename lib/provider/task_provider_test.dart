import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/provider/task_provider.dart';
import 'package:task_manager/repositories/task_repositoty.dart';
import 'package:task_manager/validators.dart';

class FakeTaskRepository implements TaskRepository {
  final List<Task> store;
  bool shouldFail = false;
  int _nextId = 100;

  FakeTaskRepository(List<Task> initial) : store = List.of(initial);

  void _check() {
    if (shouldFail) throw Exception('DB error');
  }

  @override
  Future<List<Task>> getAll() async {
    _check();
    return List.of(store);
  }

  @override
  Future<Task> add(Task task) async {
    _check();
    final saved = task.copyWith(id: _nextId++);
    store.add(saved);
    return saved;
  }

  @override
  Future<void> update(Task task) async {
    _check();
    final i = store.indexWhere((t) => t.id == task.id);
    if (i != -1) store[i] = task;
  }

  @override
  Future<void> delete(int id) async {
    _check();
    store.removeWhere((t) => t.id == id);
  }
}

void main() {
  final t1 = Task(id: 1, title: 'Buy milk', dueDate: DateTime(2026, 12, 20));
  final t2 = Task(
      id: 2, title: 'Buy gift', dueDate: DateTime(2026, 12, 10), isCompleted: true);
  final t3 = Task(id: 3, title: 'Write report', dueDate: DateTime(2026, 12, 15));

  late FakeTaskRepository repo;
  late TaskProvider provider;

  setUp(() async {
    repo = FakeTaskRepository([t1, t2, t3]);
    provider = TaskProvider(repository: repo);
    await provider.loadTasks();
  });

  group('TaskProvider filtering and search', () {
    test('pending filter returns only incomplete tasks', () {
      provider.setFilter(TaskFilter.pending);
      expect(provider.visibleTasks.map((t) => t.id), [3, 1]);
    });

    test('completed filter returns only completed tasks', () {
      provider.setFilter(TaskFilter.completed);
      expect(provider.visibleTasks.map((t) => t.id), [2]);
    });

    test('search is case-insensitive and matches title', () {
      provider.setSearchQuery('BUY');
      expect(provider.visibleTasks.length, 2);
    });

    test('filter and search work together', () {
      provider.setFilter(TaskFilter.pending);
      provider.setSearchQuery('buy');
      expect(provider.visibleTasks.map((t) => t.id), [1]);
    });

    test('tasks are sorted by due date', () {
      expect(provider.visibleTasks.map((t) => t.id), [2, 3, 1]);
    });
  });

  group('TaskProvider actions', () {
    test('summary counts are correct', () {
      expect(provider.totalCount, 3);
      expect(provider.pendingCount, 2);
      expect(provider.completedCount, 1);
    });

    test('toggleStatus flips status and saves it', () async {
      await provider.toggleStatus(t1);
      expect(provider.completedCount, 2);
      expect(repo.store.firstWhere((t) => t.id == 1).isCompleted, true);
    });

    test('addTask rejects an empty title', () async {
      final ok = await provider.addTask(
          Task(title: '   ', dueDate: DateTime(2026, 12, 25)));
      expect(ok, false);
      expect(provider.totalCount, 3);
    });

    test('addTask saves a valid task and trims the title', () async {
      final ok = await provider.addTask(
          Task(title: '  New task  ', dueDate: DateTime(2026, 12, 25)));
      expect(ok, true);
      expect(provider.totalCount, 4);
      expect(repo.store.last.title, 'New task');
    });

    test('deleteTask removes the task', () async {
      await provider.deleteTask(1);
      expect(provider.totalCount, 2);
      expect(repo.store.any((t) => t.id == 1), false);
    });

    test('repository failure sets an error and does not crash', () async {
      repo.shouldFail = true;
      final ok = await provider.deleteTask(1);
      expect(ok, false);
      expect(provider.errorMessage, isNotNull);
      expect(provider.totalCount, 3); // list unchanged
    });
  });

  group('Validators and model', () {
    test('title validator rejects empty and short input', () {
      expect(Validators.title(''), isNotNull);
      expect(Validators.title('   '), isNotNull);
      expect(Validators.title('ab'), isNotNull);
      expect(Validators.title('Valid title'), isNull);
    });

    test('Task toMap and fromMap round trip', () {
      final original = Task(
        id: 5,
        title: 'Round trip',
        description: 'desc',
        dueDate: DateTime(2026, 12, 31),
        isCompleted: true,
        priority: Priority.high,
      );
      final copy = Task.fromMap(original.toMap());
      expect(copy.id, original.id);
      expect(copy.title, original.title);
      expect(copy.description, original.description);
      expect(copy.dueDate, original.dueDate);
      expect(copy.isCompleted, original.isCompleted);
      expect(copy.priority, original.priority);
    });
  });
}