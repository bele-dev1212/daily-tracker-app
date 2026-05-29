import 'package:flutter/material.dart';

class TaskModel {
  String id;
  String title;
  bool isDone;
  String category;

  TaskModel({
    required this.id,
    required this.title,
    this.isDone = false,
    this.category = 'Personal',
  });

  factory TaskModel.fromMap(Map<dynamic, dynamic> map, String key) {
    return TaskModel(
      id: key,
      title: map['title'] ?? '',
      isDone: map['isDone'] ?? false,
      category: map['category'] ?? 'Personal',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
      'category': category,
    };
  }

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Work':
        return Colors.orange;
      case 'Fitness':
        return Colors.green;
      case 'Urgent':
        return Colors.red;
      case 'Shopping':
        return Colors.blue;
      default:
        return Colors.purple;
    }
  }
}
