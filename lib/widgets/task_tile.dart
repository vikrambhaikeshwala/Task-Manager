import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  bool get _isOverdue {
    if (task.isCompleted) return false;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return task.dueDate.isBefore(todayDate);
  }

  Color _priorityColor() {
    switch (task.priority) {
      case Priority.high:
        return Colors.red;
      case Priority.medium:
        return Colors.orange;
      case Priority.low:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = task.isCompleted;

    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      decoration: done ? TextDecoration.lineThrough : null,
      color: done ? theme.colorScheme.outline : null,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: done ? theme.colorScheme.surfaceContainerHighest.withOpacity(0.5) : null,
      child: ListTile(
        onTap: onEdit,
        leading: Checkbox(value: done, onChanged: (_) => onToggle()),
        title: Text(task.title, style: titleStyle),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty)
              Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.event,
                    size: 14, color: _isOverdue ? Colors.red : theme.colorScheme.outline),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd MMM yyyy').format(task.dueDate),
                  style: TextStyle(
                    color: _isOverdue ? Colors.red : theme.colorScheme.outline,
                    fontSize: 12,
                  ),
                ),
                if (_isOverdue)
                  const Text('  (Overdue)',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                const Spacer(),
                _PriorityBadge(label: task.priority.name, color: _priorityColor()),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete',
          onPressed: onDelete,
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _PriorityBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(label.toUpperCase(),
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}