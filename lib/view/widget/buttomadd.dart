import 'package:flutter/material.dart';
import 'package:smarttodoapp/model/task.dart';
import 'package:smarttodoapp/services/firestore_service.dart';

class FloatingActionButtonCompose extends StatelessWidget {
  const FloatingActionButtonCompose({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showAddTaskDialog(context),
      child: const Icon(Icons.add),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final firestoreService = FirestoreService();
    Priority selectedPriority = Priority.medium;
    Category selectedCategory = Category.other; 

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nouvelle tâche'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Titre'),
                maxLength: 50,
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
              ),
              DropdownButtonFormField<Priority>(
                value: selectedPriority,
                decoration: const InputDecoration(labelText: 'Priorité'),
                items: Priority.values.map((p) => DropdownMenuItem(
                  value: p,
                  child: Row(children: [
                    Icon(getPriorityIcon(p), color: getPriorityColor(p), size: 20),
                    const SizedBox(width: 8),
                    Text(p.name.toUpperCase()),
                  ]),
                )).toList(),
                onChanged: (value) => setDialogState(() => selectedPriority = value!),
              ),
              DropdownButtonFormField<Category>( // ← NOUVEAU !
                value: selectedCategory,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: Category.values.map((c) => DropdownMenuItem(
                  value: c,
                  child: Row(children: [
                    Icon(getCategoryIcon(c), color: getCategoryColor(c), size: 20),
                    const SizedBox(width: 8),
                    Text(c.name.toUpperCase()),
                  ]),
                )).toList(),
                onChanged: (value) => setDialogState(() => selectedCategory = value!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isNotEmpty) {
                  await firestoreService.addTask(
                    titleController.text.trim(),
                    descController.text.trim().isEmpty ? null : descController.text.trim(),
                    selectedPriority,
                    selectedCategory, // ← NOUVEAU
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

}


IconData getPriorityIcon(Priority priority) {
  switch (priority) {
    case Priority.high: return Icons.priority_high;
    case Priority.medium: return Icons.flag;
    case Priority.low: return Icons.keyboard_arrow_down;
  }
}

Color getPriorityColor(Priority priority) {
  switch (priority) {
    case Priority.high: return Colors.red.shade600;
    case Priority.medium: return Colors.orange.shade600;
    case Priority.low: return Colors.green.shade600;
  }
}


IconData getCategoryIcon(Category category) {
  switch (category) {
    case Category.work: return Icons.work;
    case Category.personal: return Icons.person;
    case Category.health: return Icons.favorite;
    case Category.shopping: return Icons.shopping_cart;
    case Category.other: return Icons.category;
  }
}

Color getCategoryColor(Category category) {
  switch (category) {
    case Category.work: return Colors.blue.shade600;
    case Category.personal: return Colors.purple.shade600;
    case Category.health: return Colors.green.shade600;
    case Category.shopping: return Colors.orange.shade600;
    case Category.other: return Colors.grey.shade600;
  }
}

