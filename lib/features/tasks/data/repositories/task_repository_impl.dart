import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/entities/task.dart';
import 'package:whatbytes_task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:whatbytes_task_manager/features/tasks/data/models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final FirebaseFirestore _firestore;

  TaskRepositoryImpl(this._firestore);

  Stream<List<Task>> getTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map<Task>((doc) => TaskModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<void> addTask(Task task) {
    final model = TaskModel.fromDomain(task);
    return _firestore.collection('tasks').add(model.toFirestore());
  }

  @override
  Future<void> updateTask(Task task) {
    final model = TaskModel.fromDomain(task);
    return _firestore
        .collection('tasks')
        .doc(task.id)
        .update(model.toFirestore());
  }

  @override
  Future<void> deleteTask(String taskId) {
    return _firestore.collection('tasks').doc(taskId).delete();
  }
}
