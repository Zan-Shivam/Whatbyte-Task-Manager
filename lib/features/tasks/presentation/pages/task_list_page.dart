import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:whatbytes_task_manager/features/auth/presentation/providers/auth_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/providers/task_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/task_card.dart';
import 'package:whatbytes_task_manager/features/tasks/presentation/widgets/add_task_bottom_sheet.dart';

class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({super.key});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddTask(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTaskBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(filteredTasksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF7B61FF), // Top part background
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: tasksAsync.when(
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return const Center(child: Text('No tasks found'));
                  }
                  
                  final groupedTasks = _groupTasks(tasks);
                  
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    itemCount: groupedTasks.length,
                    itemBuilder: (context, index) {
                      final item = groupedTasks[index];
                      if (item is String) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16, top: 8),
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF090A0A),
                            ),
                          ),
                        );
                      } else {
                        return TaskCard(task: item as Task);
                      }
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTask(context),
        backgroundColor: const Color(0xFF7B61FF),
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.grid_view_rounded, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
                    style: const TextStyle(color: Color(0xFF090A0A)),
                    decoration: const InputDecoration(
                      hintText: 'Search tasks...',
                      hintStyle: TextStyle(color: Color(0xFF8D8D8D)),
                      prefixIcon: Icon(Icons.search, color: Color(0xFF7B61FF)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Today, ${DateFormat('d MMM').format(DateTime.now())}',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'My tasks',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Status Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip<TaskStatusFilter>(
                  provider: statusFilterProvider,
                  value: TaskStatusFilter.all,
                  label: 'All',
                ),
                _buildFilterChip<TaskStatusFilter>(
                  provider: statusFilterProvider,
                  value: TaskStatusFilter.incomplete,
                  label: 'Active',
                ),
                _buildFilterChip<TaskStatusFilter>(
                  provider: statusFilterProvider,
                  value: TaskStatusFilter.completed,
                  label: 'Completed',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Priority Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPriorityChip(null, 'All Priorities'),
                ...TaskPriority.values.map((p) => _buildPriorityChip(p, p.name.toUpperCase())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip<T>({
    required StateProvider<T> provider,
    required T value,
    required String label,
  }) {
    final selectedValue = ref.watch(provider);
    final isSelected = selectedValue == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            ref.read(provider.notifier).state = value;
          }
        },
        selectedColor: Colors.white,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF7B61FF) : const Color(0xFF4A4E69),
          fontWeight: FontWeight.bold,
        ),
        checkmarkColor: const Color(0xFF7B61FF),
        side: isSelected 
            ? const BorderSide(color: Color(0xFF7B61FF), width: 1) 
            : BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildPriorityChip(TaskPriority? priority, String label) {
    final selectedPriority = ref.watch(priorityFilterProvider);
    final isSelected = selectedPriority == priority;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          ref.read(priorityFilterProvider.notifier).state = selected ? priority : null;
        },
        selectedColor: Colors.white,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF7B61FF) : const Color(0xFF4A4E69),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        checkmarkColor: const Color(0xFF7B61FF),
        side: isSelected 
            ? const BorderSide(color: Color(0xFF7B61FF), width: 1) 
            : BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.list_alt_rounded, color: Color(0xFF7B61FF)),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.calendar_month_rounded, color: Colors.grey),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  List<dynamic> _groupTasks(List<Task> tasks) {
    final List<dynamic> items = [];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    final todayTasks = tasks.where((t) => _isSameDay(t.dueDate, today)).toList();
    final tomorrowTasks = tasks.where((t) => _isSameDay(t.dueDate, tomorrow)).toList();
    final laterTasks = tasks.where((t) => t.dueDate.isAfter(tomorrow)).toList();

    if (todayTasks.isNotEmpty) {
      items.add('Today');
      items.addAll(todayTasks);
    }
    if (tomorrowTasks.isNotEmpty) {
      items.add('Tomorrow');
      items.addAll(tomorrowTasks);
    }
    if (laterTasks.isNotEmpty) {
      items.add('Later');
      items.addAll(laterTasks);
    }
    
    return items;
  }

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }
}
