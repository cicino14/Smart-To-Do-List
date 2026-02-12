import 'package:flutter/material.dart';
import 'package:smarttodoapp/model/task.dart';
import 'package:smarttodoapp/services/firestore_service.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Category? _selectedCategory = null;
  final FirestoreService firestoreService = FirestoreService();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Task> _filterTasks(List<Task> allTasks) {
    return allTasks.where((task) {
      final matchesSearch = _searchController.text.isEmpty ||
          task.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          (task.description?.toLowerCase().contains(_searchController.text.toLowerCase()) ?? false);
      
      final matchesCategory = _selectedCategory == null || task.category == _selectedCategory;
      
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade400, Colors.purple.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: StreamBuilder<List<Task>>(
            stream: firestoreService.getTasks(),
            builder: (context, snapshot) {
              final tasks = snapshot.data ?? [];
              final doneCount = tasks.where((t) => t.isDone).length;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatCard('Total', tasks.length.toString(), Icons.list),
                  _StatCard('Fait', '$doneCount', Icons.check_circle),
                  _StatCard('Todo', '${tasks.length - doneCount}', Icons.pending),
                ],
              );
            },
          ),
        ),
        
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher tâches...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
                onChanged: (value) => setState(() {}),
              ),
              const SizedBox(height: 12),
              /*SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Toutes',
                      icon: Icons.all_inclusive,
                      isSelected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    ...Category.values.map((cat) => _FilterChip(
                      label: cat.name.toUpperCase(),
                      icon: getCategoryIcon(cat),
                      color: getCategoryColor(cat),
                      isSelected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    )),
                  ],
                ),
              ),*/
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.start,
                children: [
                  _FilterChip(
                    label: 'Toutes',
                    icon: Icons.all_inclusive,
                    isSelected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                  ...Category.values.map((cat) => _FilterChip(
                    label: cat.name.toUpperCase(),
                    icon: getCategoryIcon(cat),
                    color: getCategoryColor(cat),
                    isSelected: _selectedCategory == cat,
                    onTap: () => setState(() => _selectedCategory = cat),
                  )),
                ],
              ),
            ],
          ),
        ),
        
        Expanded(
          child: StreamBuilder<List<Task>>(
            stream: firestoreService.getTasks(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allTasks = snapshot.data ?? [];
              final filteredTasks = _filterTasks(allTasks);

              if (filteredTasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchController.text.isNotEmpty || _selectedCategory != null 
                            ? Icons.search_off 
                            : Icons.task_alt, 
                        size: 80, 
                        color: Colors.grey
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchController.text.isNotEmpty 
                            ? 'Aucune tâche trouvée' 
                            : _selectedCategory != null
                                ? 'Aucune tâche ${_selectedCategory!.name.toUpperCase()}'
                                : 'Aucune tâche\nAppuie + pour commencer !', 
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  return _TaskCard(
                    task: task,
                    onToggle: () => firestoreService.toggleTask(task.id),
                    onDelete: () => firestoreService.deleteTask(task.id),
                    onEdit: () => _showEditDialog(context, task, firestoreService),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  
  void _showEditDialog(BuildContext context, Task task, FirestoreService firestore) {
    final titleController = TextEditingController(text: task.title);
    final descController = TextEditingController(text: task.description ?? '');
    Priority selectedPriority = task.priority;
    Category selectedCategory = task.category;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.edit, color: Colors.orange),
              SizedBox(width: 12),
              Text('Modifier tâche', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Titre',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLength: 50,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'Description (optionnel)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                
                DropdownButtonFormField<Priority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(labelText: 'Priorité'),
                  items: Priority.values.map((priority) => DropdownMenuItem(
                    value: priority,
                    child: Row(
                      children: [
                        Icon(getPriorityIcon(priority), 
                            color: getPriorityColor(priority), size: 20),
                        const SizedBox(width: 12),
                        Text(priority.name.toUpperCase()),
                      ],
                    ),
                  )).toList(),
                  onChanged: (value) => setDialogState(() => selectedPriority = value!),
                ),
                const SizedBox(height: 16),
                
                DropdownButtonFormField<Category>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Catégorie'),
                  items: Category.values.map((category) => DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(getCategoryIcon(category), 
                            color: getCategoryColor(category), size: 20),
                        const SizedBox(width: 12),
                        Text(category.name.toUpperCase()),
                      ],
                    ),
                  )).toList(),
                  onChanged: (value) => setDialogState(() => selectedCategory = value!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                // Supprime ancienne + crée nouvelle
                await firestore.deleteTask(task.id);
                await firestore.addTask(
                  titleController.text.trim(),
                  descController.text.trim().isEmpty ? null : descController.text.trim(),
                  selectedPriority,
                  selectedCategory,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tâche modifiée !')),
                );
              },
              child: const Text('Sauvegarder'),
            ),
          ],
        ),
      ),
    );
  }


  Widget _StatCard(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _FilterChip({
    required String label,
    required IconData icon,
    Color? color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        avatar: Icon(icon, color: color, size: 18),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: color?.withOpacity(0.2),
        backgroundColor: Colors.grey.shade100,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}




class _TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _TaskCard({
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      confirmDismiss: (_) async {
        return true;
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        elevation: task.isDone ? 1 : 4,
        color: task.isDone ? Colors.grey.shade100 : Colors.white,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Transform.scale(
            scale: 0.9,
            child: Checkbox(
              value: task.isDone,
              onChanged: (_) => onToggle(),
              activeColor: Colors.blue.shade600,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              decoration: task.isDone ? TextDecoration.lineThrough : null,
              color: task.isDone ? Colors.grey.shade600 : Colors.black87,
            ),
          ),
          
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.description != null) ...[
                Text(
                  task.description!,
                  style: TextStyle(
                    color: task.isDone ? Colors.grey.shade500 : Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              
              Row(
                children: [
                  Icon(getPriorityIcon(task.priority), 
                      color: getPriorityColor(task.priority), 
                      size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${task.priority.name.toUpperCase()}',
                    style: TextStyle(
                      color: getPriorityColor(task.priority),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              
              Row(
                children: [
                  Icon(getCategoryIcon(task.category), 
                      color: getCategoryColor(task.category), 
                      size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${task.category.name.toUpperCase()}',
                    style: TextStyle(
                      color: getCategoryColor(task.category),
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),


          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit, color: Colors.orange),
                tooltip: 'Modifier',
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Supprimer',
              ),
            ],
          ),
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