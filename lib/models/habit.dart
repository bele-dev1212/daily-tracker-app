class Habit {
  String? id;
  String title;
  String description;
  String category;
  String color;
  DateTime createdAt;
  String frequency;
  List<String> completedDates;
  String? userId;
  int targetCount;
  String icon;
  bool isActive;

  Habit({
    this.id,
    required this.title,
    this.description = '',
    this.category = 'Health',
    this.color = '#6366F1',
    required this.createdAt,
    this.frequency = 'daily',
    this.completedDates = const [],
    this.userId,
    this.targetCount = 1,
    this.icon = '🎯',
    this.isActive = true,
  });

  Habit copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? color,
    DateTime? createdAt,
    String? frequency,
    List<String>? completedDates,
    String? userId,
    int? targetCount,
    String? icon,
    bool? isActive,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      frequency: frequency ?? this.frequency,
      completedDates: completedDates ?? this.completedDates,
      userId: userId ?? this.userId,
      targetCount: targetCount ?? this.targetCount,
      icon: icon ?? this.icon,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
      'frequency': frequency,
      'completedDates': completedDates,
      'userId': userId,
      'targetCount': targetCount,
      'icon': icon,
      'isActive': isActive,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json, String id) {
    return Habit(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'Health',
      color: json['color'] ?? '#6366F1',
      createdAt: DateTime.parse(json['createdAt']),
      frequency: json['frequency'] ?? 'daily',
      completedDates: List<String>.from(json['completedDates'] ?? []),
      userId: json['userId'],
      targetCount: json['targetCount'] ?? 1,
      icon: json['icon'] ?? '🎯',
      isActive: json['isActive'] ?? true,
    );
  }

  // Check if habit was completed today
  bool isCompletedToday() {
    final today = DateTime.now();
    final todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return completedDates.contains(todayString);
  }

  // Calculate current consecutive days streak
  int getStreak() {
    if (completedDates.isEmpty) return 0;

    final sortedDates = completedDates
        .map((date) => DateTime.parse(date))
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    final today = DateTime.now();

    for (int i = 0; i < sortedDates.length; i++) {
      final date = sortedDates[i];
      final expectedDate = today.subtract(Duration(days: i));

      if (date.year == expectedDate.year &&
          date.month == expectedDate.month &&
          date.day == expectedDate.day) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  // Calculate overall completion rate since creation
  double getCompletionRate() {
    if (completedDates.isEmpty) return 0.0;

    final now = DateTime.now();
    final daysSinceCreated = now.difference(createdAt).inDays + 1;

    return completedDates.length / daysSinceCreated;
  }
}
