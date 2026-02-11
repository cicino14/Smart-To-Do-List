import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smarttodoapp/model/task.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _userId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Récupérer toutes les tâches de l'utilisateur
  Stream<List<Task>> getTasks() {
    if (_userId.isEmpty) return Stream.value([]);
    
    return _db
        .collection('users')
        .doc(_userId)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList());
  }

  // Ajouter une tâche
  Future<void> addTask(String title, [String? description, Priority priority = Priority.medium, Category? category]) async {
  if (_userId.isEmpty) return;
  
  await _db.collection('users').doc(_userId).collection('tasks').add({
    'title': title,
    'description': description,
    'isDone': false,
    'createdAt': Timestamp.fromDate(DateTime.now()),
    'priority': priority.name,
    'category': category?.name ?? 'other',
  });
}

  // Toggle tâche terminée
  Future<void> toggleTask(String taskId) async {
    if (_userId.isEmpty) return;
    
    DocumentReference docRef = _db
        .collection('users')
        .doc(_userId)
        .collection('tasks')
        .doc(taskId);

    await _db.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(docRef);
      if (snapshot.exists) {
        Map data = snapshot.data() as Map;
        await transaction.update(docRef, {'isDone': !(data['isDone'] ?? false)});
      }
    });
  }

  // Supprimer tâche
  Future<void> deleteTask(String taskId) async {
    if (_userId.isEmpty) return;
    
    await _db
        .collection('users')
        .doc(_userId)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }
}
