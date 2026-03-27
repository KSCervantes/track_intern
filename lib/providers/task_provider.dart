import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class TaskProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<TaskModel> _tasks = [];
  bool _isLoading = false;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;

  List<TaskModel> get pendingTasks =>
      _tasks.where((task) => task.status == 'pending').toList();

  List<TaskModel> get inProgressTasks =>
      _tasks.where((task) => task.status == 'in_progress').toList();

  List<TaskModel> get completedTasks =>
      _tasks.where((task) => task.status == 'completed').toList();

  double get completionPercentage {
    if (_tasks.isEmpty) return 0.0;
    return (completedTasks.length / _tasks.length) * 100;
  }

  Future<void> loadTasks(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // First try with orderBy, if it fails (no index), load without orderBy and sort in memory
      QuerySnapshot snapshot;
      try {
        snapshot = await _firestore
            .collection('tasks')
            .where('assignedTo', isEqualTo: userId)
            .orderBy('deadline', descending: false)
            .get();
      } catch (e) {
        // If orderBy fails (likely missing index), load without orderBy
        print('Warning: Could not order by deadline, loading without order: $e');
        snapshot = await _firestore
            .collection('tasks')
            .where('assignedTo', isEqualTo: userId)
            .get();
      }

      _tasks = snapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();
      
      // Sort by deadline if not already sorted
      _tasks.sort((a, b) => a.deadline.compareTo(b.deadline));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading tasks: $e');
      _isLoading = false;
      _tasks = []; // Clear tasks on error
      notifyListeners();
    }
  }

  Future<void> addTask(TaskModel task) async {
    try {
      await _firestore.collection('tasks').add(task.toMap());
      notifyListeners();
    } catch (e) {
      print('Error adding task: $e');
    }
  }

  Future<void> updateTaskStatus(String taskId, String status) async {
    try {
      Map<String, dynamic> updates = {'status': status};

      if (status == 'completed') {
        updates['completedAt'] = Timestamp.now();
      }

      await _firestore.collection('tasks').doc(taskId).update(updates);

      int index = _tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        TaskModel oldTask = _tasks[index];
        _tasks[index] = TaskModel(
          id: oldTask.id,
          title: oldTask.title,
          description: oldTask.description,
          assignedBy: oldTask.assignedBy,
          assignedByName: oldTask.assignedByName,
          assignedTo: oldTask.assignedTo,
          assignedToName: oldTask.assignedToName,
          deadline: oldTask.deadline,
          status: status,
          createdAt: oldTask.createdAt,
          completedAt: status == 'completed' ? DateTime.now() : null,
        );
      }

      notifyListeners();
    } catch (e) {
      print('Error updating task status: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();
    } catch (e) {
      print('Error deleting task: $e');
    }
  }
}
