import 'package:flutter/material.dart';
import 'package:smarttodoapp/model/task.dart';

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