import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/task_provider.dart';


class FilterChips extends StatelessWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: TaskFilter.values.map((f) {
          final label = f.name[0].toUpperCase() + f.name.substring(1);
          return ChoiceChip(
            label: Text(label),
            selected: provider.filter == f,
            onSelected: (_) => context.read<TaskProvider>().setFilter(f),
          );
        }).toList(),
      ),
    );
  }
}