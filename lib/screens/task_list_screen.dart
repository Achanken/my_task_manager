import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'task_detail_screen.dart';

enum TaskFilter { all, pending, completed }
enum TaskSort { dueDate, priority }

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final List<Task> _tasks = [
    Task(
      title: 'Finish final year strong',
      description: 'Complete all assignments and prepare for the final exams in software engineering.',
      category: 'School',
      priority: 'High',
      dueDate: DateTime.now().add(const Duration(days: 12)),
    ),
    Task(
      title: 'Master a new programming language',
      description: 'Study Dart and Flutter daily to improve my mobile application development skills.',
      category: 'Personal',
      priority: 'Medium',
      dueDate: DateTime.now().add(const Duration(days: 18)),
    ),
    Task(
      title: 'Build a clean task manager app',
      description: 'Finish the assignment app with filtering, sorting, and polished design.',
      category: 'Work',
      priority: 'High',
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
  ];
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.dueDate;
  String _searchQuery = '';
  bool _isSearching = false;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  String? _selectedPriority;
  DateTime? _selectedDueDate;

  final List<String> _categories = ['School', 'Personal', 'Health', 'Work'];
  final List<String> _priorities = ['Low', 'Medium', 'High'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<Task> get _filteredTasks {
    final lowerQuery = _searchQuery.trim().toLowerCase();
    final filtered = _tasks.where((task) {
      final matchesSearch = lowerQuery.isEmpty || task.title.toLowerCase().contains(lowerQuery);
      final matchesFilter = _filter == TaskFilter.all ||
          (_filter == TaskFilter.pending && !task.isCompleted) ||
          (_filter == TaskFilter.completed && task.isCompleted);
      return matchesSearch && matchesFilter;
    }).toList();

    if (_sort == TaskSort.dueDate) {
      filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    } else {
      const priorityOrder = {'High': 0, 'Medium': 1, 'Low': 2};
      filtered.sort((a, b) => priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!));
    }

    return filtered;
  }

  int get _completedCount => _tasks.where((task) => task.isCompleted).length;
  int get _pendingCount => _tasks.where((task) => !task.isCompleted).length;

  void _updateTask(int index, Task updatedTask) {
    setState(() {
      _tasks[index] = updatedTask;
    });
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  void _clearAllTasks() async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Clear all tasks'),
              content: const Text('Are you sure you want to delete every task?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
              ],
            );
          },
        ) ??
        false;
    if (confirmed) {
      setState(() {
        _tasks.clear();
      });
    }
  }

  void _showSortMenu(TaskSort selected) {
    setState(() {
      _sort = selected;
    });
  }

  void _showTaskForm({Task? task, int? index}) {
    if (task != null) {
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _selectedCategory = task.category;
      _selectedPriority = task.priority;
      _selectedDueDate = task.dueDate;
    } else {
      _titleController.clear();
      _descriptionController.clear();
      _selectedCategory = null;
      _selectedPriority = null;
      _selectedDueDate = null;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    task == null ? 'Add New Task' : 'Edit Task',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Enter a description' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: _categories.map((category) {
                      return DropdownMenuItem(value: category, child: Text(category));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedCategory = value),
                    validator: (value) => value == null ? 'Choose a category' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedPriority,
                    decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder()),
                    items: _priorities.map((priority) {
                      return DropdownMenuItem(value: priority, child: Text(priority));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedPriority = value),
                    validator: (value) => value == null ? 'Choose a priority' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (pickedDate != null) {
                              setState(() => _selectedDueDate = pickedDate);
                            }
                          },
                          child: Text(_selectedDueDate == null ? 'Select due date' : 'Due: ${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate() && _selectedDueDate != null) {
                        final newTask = Task(
                          title: _titleController.text.trim(),
                          description: _descriptionController.text.trim(),
                          category: _selectedCategory!,
                          priority: _selectedPriority!,
                          dueDate: _selectedDueDate!,
                          isCompleted: task?.isCompleted ?? false,
                        );
                        setState(() {
                          if (task == null) {
                            _tasks.add(newTask);
                          } else {
                            _tasks[index!] = newTask;
                          }
                        });
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                    child: Text(task == null ? 'Add Task' : 'Save Changes'),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      _titleController.clear();
      _descriptionController.clear();
      _selectedCategory = null;
      _selectedPriority = null;
      _selectedDueDate = null;
    });
  }

  Future<void> _openTaskDetail(Task task) async {
    final index = _tasks.indexOf(task);
    final result = await Navigator.push<TaskDetailResult>(
      context,
      MaterialPageRoute(builder: (context) => TaskDetailScreen(task: task)),
    );

    if (result == null) {
      return;
    }

    switch (result.action) {
      case TaskDetailAction.update:
        if (result.task != null) {
          _updateTask(index, result.task!);
        }
        break;
      case TaskDetailAction.delete:
        _deleteTask(index);
        break;
      case TaskDetailAction.edit:
        _showTaskForm(task: task, index: index);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Search tasks...', border: InputBorder.none),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : const Text('My Task Manager'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              if (_isSearching) {
                _searchQuery = '';
              }
              _isSearching = !_isSearching;
            }),
          ),
          PopupMenuButton<TaskSort>(
            icon: const Icon(Icons.sort),
            onSelected: _showSortMenu,
            itemBuilder: (context) => [
              CheckedPopupMenuItem(value: TaskSort.dueDate, checked: _sort == TaskSort.dueDate, child: const Text('Sort by Due Date')),
              CheckedPopupMenuItem(value: TaskSort.priority, checked: _sort == TaskSort.priority, child: const Text('Sort by Priority')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _tasks.isEmpty ? null : _clearAllTasks,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildFilterRow(),
              const SizedBox(height: 16),
              _buildStatisticsCard(),
              const SizedBox(height: 16),
              Expanded(
                child: _filteredTasks.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        itemCount: _filteredTasks.length,
                        itemBuilder: (context, visibleIndex) {
                          final task = _filteredTasks[visibleIndex];
                          final actualIndex = _tasks.indexOf(task);
                          return Dismissible(
                            key: ValueKey(task.title + task.dueDate.toIso8601String()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(16)),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) => _deleteTask(actualIndex),
                            child: TaskCard(task: task, onTap: () => _openTaskDetail(task)),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2E7D32),
        onPressed: () => _showTaskForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildFilterButton('All', TaskFilter.all),
        _buildFilterButton('Pending', TaskFilter.pending),
        _buildFilterButton('Completed', TaskFilter.completed),
      ],
    );
  }

  Widget _buildFilterButton(String label, TaskFilter value) {
    final selected = value == _filter;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: selected ? const Color(0xFF2E7D32) : Colors.white,
            foregroundColor: selected ? Colors.white : Colors.black87,
            side: BorderSide(color: selected ? Colors.green.shade800 : Colors.grey.shade300),
          ),
          onPressed: () => setState(() => _filter = value),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    final total = _tasks.length;
    final progress = total == 0 ? 0.0 : _completedCount / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statItem('Total', total.toString()),
              _statItem('Completed', _completedCount.toString()),
              _statItem('Pending', _pendingCount.toString()),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: progress, color: const Color(0xFF2E7D32), backgroundColor: Colors.green.shade100),
          const SizedBox(height: 8),
          Text('${(progress * 100).round()}% complete', style: const TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 90, color: Colors.green.shade200),
          const SizedBox(height: 16),
          const Text('No tasks yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Add your first task to stay organized and keep track of your goals.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.black54)),
        ],
      ),
    );
  }
}
