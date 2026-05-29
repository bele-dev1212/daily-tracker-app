class Exercise {
  String? id;
  String name;
  String type; // cardio, strength, flexibility, sports
  int duration; // in minutes
  int? calories;
  String? notes;
  DateTime date;
  String? userId;
  DateTime createdAt;
  Map<String, dynamic>? details; // sets, reps, distance, etc.

  Exercise({
    this.id,
    required this.name,
    required this.type,
    required this.duration,
    this.calories,
    this.notes,
    required this.date,
    this.userId,
    required this.createdAt,
    this.details,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'duration': duration,
      'calories': calories,
      'notes': notes,
      'date': date.toIso8601String(),
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'details': details,
    };
  }

  factory Exercise.fromJson(Map<String, dynamic> json, String id) {
    return Exercise(
      id: id,
      name: json['name'] ?? '',
      type: json['type'] ?? 'cardio',
      duration: json['duration'] ?? 0,
      calories: json['calories'],
      notes: json['notes'],
      date: DateTime.parse(json['date']),
      userId: json['userId'],
      createdAt: DateTime.parse(json['createdAt']),
      details: json['details'] != null 
          ? Map<String, dynamic>.from(json['details']) 
          : null,
    );
  }

  Exercise copyWith({
    String? id,
    String? name,
    String? type,
    int? duration,
    int? calories,
    String? notes,
    DateTime? date,
    String? userId,
    DateTime? createdAt,
    Map<String, dynamic>? details,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      calories: calories ?? this.calories,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      details: details ?? this.details,
    );
  }
}