class TimeEntry {
  String? id;
  String taskId;
  DateTime startTime;
  DateTime? endTime;
  String description;
  String? userId;
  bool isRunning;

  TimeEntry({
    this.id,
    required this.taskId,
    required this.startTime,
    this.endTime,
    this.description = '',
    this.userId,
    this.isRunning = true,
  });

  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  String get formattedDuration {
    final d = duration;
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'description': description,
      'userId': userId,
      'isRunning': isRunning,
    };
  }

  factory TimeEntry.fromJson(Map<String, dynamic> json, String id) {
    return TimeEntry(
      id: id,
      taskId: json['taskId'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      description: json['description'] ?? '',
      userId: json['userId'],
      isRunning: json['isRunning'] ?? false,
    );
  }

  TimeEntry copyWith({
    String? id,
    String? taskId,
    DateTime? startTime,
    DateTime? endTime,
    String? description,
    String? userId,
    bool? isRunning,
  }) {
    return TimeEntry(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}