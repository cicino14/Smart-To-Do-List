import 'package:flutter/material.dart';
import 'package:smarttodoapp/model/task.dart';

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