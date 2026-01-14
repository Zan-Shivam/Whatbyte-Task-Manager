import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatbytes_task_manager/features/auth/presentation/providers/auth_providers.dart';
import 'package:whatbytes_task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return TaskRepositoryImpl(firestore);
});

final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final authState = ref.watch(authStateProvider);
  final repository = ref.watch(taskRepositoryProvider);

  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return repository.getTasks(user.uid);
    },
    error: (error, stack) {
      return Stream.value([]);
    },
    loading: () => Stream.value([]),
  );
});

// Filtering logic
enum TaskStatusFilter { all, completed, incomplete }

final statusFilterProvider = StateProvider<TaskStatusFilter>((ref) => TaskStatusFilter.all);
final priorityFilterProvider = StateProvider<TaskPriority?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);
  final statusFilter = ref.watch(statusFilterProvider);
  final priorityFilter = ref.watch(priorityFilterProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

  return tasksAsync.whenData((tasks) {
    return tasks.where((task) {
      final matchesStatus = statusFilter == TaskStatusFilter.all ||
          (statusFilter == TaskStatusFilter.completed && task.isCompleted) ||
          (statusFilter == TaskStatusFilter.incomplete && !task.isCompleted);
      
      final matchesPriority = priorityFilter == null || task.priority == priorityFilter;
      
      final matchesSearch = searchQuery.isEmpty ||
          task.title.toLowerCase().contains(searchQuery) ||
          task.description.toLowerCase().contains(searchQuery);
      
      return matchesStatus && matchesPriority && matchesSearch;
    }).toList();
  });
});
