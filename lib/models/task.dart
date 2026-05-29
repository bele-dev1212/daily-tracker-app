class Task {
  String? id;
  String title;
  String description;
  String category;
  String priority;
  DateTime createdAt;
  DateTime? dueDate;
  bool isCompleted;
  String? userId;
  List<String> tags;
  int? reminderMinutes;

  Task({
    this.id,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.priority = 'Medium',
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
    this.userId,
    this.tags = const [],
    this.reminderMinutes,
  });

  // Check if task is past due date
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'userId': userId,
      'tags': tags,
      'reminderMinutes': reminderMinutes,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json, String id) {
    return Task(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      priority: json['priority'] ?? 'Medium',
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] ?? false,
      userId: json['userId'],
      tags: List<String>.from(json['tags'] ?? []),
      reminderMinutes: json['reminderMinutes'],
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? priority,
    DateTime? createdAt,
    DateTime? dueDate,
    bool? isCompleted,
    String? userId,
    List<String>? tags,
    int? reminderMinutes,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      userId: userId ?? this.userId,
      tags: tags ?? this.tags,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }
}
