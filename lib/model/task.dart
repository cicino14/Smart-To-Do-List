import 'package:cloud_firestore/cloud_firestore.dart';

enum Priority { low, medium, high } 

enum Category { work, personal, health, shopping, other }

class Task {
  final String id;
  final String title;
  final String? description;
  final bool isDone;
  final DateTime createdAt;
  final Priority priority; 
  final Category category;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.isDone = false,
    required this.createdAt,
    this.priority = Priority.medium,
    this.category = Category.other,
  });

  factory Task.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return Task(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'],
      isDone: data['isDone'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      priority: Priority.values.firstWhere( 
        (p) => p.toString() == 'Priority.${data['priority'] ?? 'medium'}',
        orElse: () => Priority.medium,
      ),
      category: Category.values.firstWhere(
        (c) => c.toString() == 'Category.${data['category'] ?? 'other'}',
        orElse: () => Category.other,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'isDone': isDone,
      'createdAt': Timestamp.fromDate(createdAt),
      'priority': priority.name,
      'category': category.name,
    };
  }
}
