import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager/provider/theme_provider.dart';
import '../models/task.dart';
import '../provider/task_provider.dart';
import '../screen/task_form_screen.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips.dart';
import '../widgets/summary_card.dart';
import '../widgets/task_tile.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openForm([Task? task]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
  }

  Future<void> _confirmDelete(Task task) async {
    final confirmed = await ConfirmDeleteDialog.show(context, task.title);
    if (!confirmed || task.id == null) return;
    if (!mounted) return;

    final provider = context.read<TaskProvider>();
    final ok = await provider.deleteTask(task.id!);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Task deleted' : (provider.errorMessage ?? 'Error'))),
    );
  }

  Future<void> _toggle(Task task) async {
    final provider = context.read<TaskProvider>();
    final ok = await provider.toggleStatus(task);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(context.watch<ThemeProvider>().isDark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () => context.read<ThemeProvider>().toggle(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: Column(
        children: [
          const SummaryCard(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by title',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: provider.searchQuery.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<TaskProvider>().setSearchQuery('');
                  },
                ),
              ),
              onChanged: (v) => context.read<TaskProvider>().setSearchQuery(v),
            ),
          ),
          const FilterChips(),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(provider, tasks)),
        ],
      ),
    );
  }

  Widget _buildBody(TaskProvider provider, List<Task> tasks) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (tasks.isEmpty) {
      if (!provider.hasAnyTasks) {
        return const EmptyState(
          icon: Icons.checklist,
          title: 'No tasks yet',
          subtitle: 'Tap "Add Task" to create your first task.',
        );
      }
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No matching tasks',
        subtitle: 'Try a different search or filter.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 90), // space for the FAB
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskTile(
          key: ValueKey(task.id),
          task: task,
          onToggle: () => _toggle(task),
          onEdit: () => _openForm(task),
          onDelete: () => _confirmDelete(task),
        );
      },
    );
  }
}
