class JournalEntry {
  String? id;
  String title;
  String content;
  DateTime createdAt;
  DateTime? updatedAt;
  String? userId;
  List<String> tags;
  String? mood;
  bool isFavorite;
  String? weather;

  JournalEntry({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.userId,
    this.tags = const [],
    this.mood,
    this.isFavorite = false,
    this.weather,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'userId': userId,
      'tags': tags,
      'mood': mood,
      'isFavorite': isFavorite,
      'weather': weather,
    };
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json, String id) {
    return JournalEntry(
      id: id,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      userId: json['userId'],
      tags: List<String>.from(json['tags'] ?? []),
      mood: json['mood'],
      isFavorite: json['isFavorite'] ?? false,
      weather: json['weather'],
    );
  }

  JournalEntry copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
    List<String>? tags,
    String? mood,
    bool? isFavorite,
    String? weather,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      tags: tags ?? this.tags,
      mood: mood ?? this.mood,
      isFavorite: isFavorite ?? this.isFavorite,
      weather: weather ?? this.weather,
    );
  }
}