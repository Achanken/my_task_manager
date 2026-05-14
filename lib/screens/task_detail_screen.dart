import 'package:flutter/material.dart';
import '../models/task.dart';

enum TaskDetailAction { update, delete, edit }

class TaskDetailResult {
  const TaskDetailResult({required this.action, this.task});

  final TaskDetailAction action;
  final Task? task;
}

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    super.key,
    required this.task,
  });

  final Task task;

  String get _formattedDate {
    return '${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: _priorityBackgroundColor,
                  child: Icon(_taskCategoryIcon, color: _taskPriorityColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(task.category, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(task.description, style: const TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 24),
            _detailRow('Priority', task.priority),
            const SizedBox(height: 12),
            _detailRow('Due date', _formattedDate),
            const SizedBox(height: 12),
            _detailRow('Status', task.isCompleted ? 'Completed' : 'Pending', valueColor: task.isCompleted ? Colors.green : Colors.orange),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: _taskPriorityColor),
              icon: Icon(task.isCompleted ? Icons.undo : Icons.check_circle_outline),
              label: Text(task.isCompleted ? 'Mark Incomplete' : 'Mark Complete'),
              onPressed: () {
                final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
                Navigator.pop(context, TaskDetailResult(action: TaskDetailAction.update, task: updatedTask));
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Edit Task'),
              onPressed: () {
                Navigator.pop(context, const TaskDetailResult(action: TaskDetailAction.edit));
              },
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text('Delete Task', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Delete task?'),
                          content: const Text('Are you sure you want to delete this task?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                          ],
                        );
                      },
                    ) ??
                    false;
                if (confirmed) {
                  Navigator.pop(context, const TaskDetailResult(action: TaskDetailAction.delete));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Color get _taskPriorityColor {
    switch (task.priority) {
      case 'High':
        return Colors.red.shade600;
      case 'Medium':
        return Colors.orange.shade700;
      case 'Low':
        return Colors.green.shade700;
      default:
        return Colors.grey.shade600;
    }
  }

  Color get _priorityBackgroundColor {
    return Color.fromARGB(38, _taskPriorityColor.r.round(), _taskPriorityColor.g.round(), _taskPriorityColor.b.round());
  }

  IconData get _taskCategoryIcon {
    switch (task.category) {
      case 'School':
        return Icons.school;
      case 'Personal':
        return Icons.person;
      case 'Health':
        return Icons.fitness_center;
      case 'Work':
        return Icons.work;
      default:
        return Icons.label;
    }
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(fontSize: 16, color: valueColor ?? Colors.black87)),
      ],
    );
  }
}
