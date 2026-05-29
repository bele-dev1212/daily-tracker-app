/**
 * GOAL MODEL - DATA STRUCTURE FOR LONG-TERM OBJECTIVES
 * 
 * This model represents a long-term goal that users want to achieve.
 * It includes progress tracking, deadline management, and milestone
 * support to help users break down big objectives into manageable steps.
 * 
 * Key Features:
 * - Quantifiable progress tracking with target values
 * - Deadline management with overdue detection
 * - Milestone system for breaking down large goals
 * - Priority levels for goal importance ranking
 * - Category organization for different life areas
 * - Automatic progress percentage calculation
 * - Flexible unit system (tasks, hours, days, etc.)
 * 
 * Data Fields:
 * - id: Unique identifier (Firebase document ID)
 * - title: Goal name (e.g., "Read 12 books this year")
 * - description: Detailed explanation or motivation
 * - category: Life area (Career, Health, Personal, etc.)
 * - createdAt: When goal was first set
 * - targetDate: Deadline for goal completion
 * - targetValue: Numeric target to achieve (e.g., 12 books)
 * - currentValue: Current progress toward target (e.g., 3 books read)
 * - unit: Measurement unit (books, hours, tasks, etc.)
 * - isCompleted: Whether goal has been achieved
 * - userId: Owner of the goal
 * - priority: Importance level (High, Medium, Low)
 * - milestones: Sub-goals or checkpoints
 * 
 * Computed Properties:
 * - progressPercentage: Completion percentage (0.0 to 1.0)
 * - daysRemaining: Days left until target date
 * - isOverdue: Whether goal is past deadline and incomplete
 * 
 * Author: Daily Tracker Team
 * Version: 1.0.0 - Goal Management System
 */

class Goal {
  String? id;                    // Unique identifier (Firebase document ID)
  String title;                  // Goal name (required)
  String description;            // Detailed explanation or motivation
  String category;               // Life area (Career, Health, Personal, etc.)
  DateTime createdAt;            // When goal was first set
  DateTime targetDate;           // Deadline for goal completion
  int targetValue;               // Numeric target to achieve (e.g., 12 books)
  int currentValue;              // Current progress toward target
  String unit;                   // Measurement unit (books, hours, tasks, etc.)
  bool isCompleted;              // Whether goal has been achieved
  String? userId;                // Owner of the goal
  String priority;               // Importance level (High, Medium, Low)
  List<String> milestones;       // Sub-goals or checkpoints

  /**
   * GOAL CONSTRUCTOR
   * 
   * Creates a new goal with required and optional parameters.
   * Sets sensible defaults for goal tracking.
   */
  Goal({
    this.id,
    required this.title,         // Required goal name
    this.description = '',       // Default to empty description
    this.category = 'General',   // Default category
    required this.createdAt,     // Required for tracking
    required this.targetDate,    // Required deadline
    required this.targetValue,   // Required target number
    this.currentValue = 0,       // Start with no progress
    this.unit = 'tasks',         // Default unit
    this.isCompleted = false,    // Start as incomplete
    this.userId,                 // Set when user creates goal
    this.priority = 'Medium',    // Default priority
    this.milestones = const [],  // Start with no milestones
  });

  /**
   * GET PROGRESS PERCENTAGE
   * 
   * Calculates completion percentage based on current vs target values.
   * Clamped between 0.0 and 1.0 to prevent overflow display issues.
   * 
   * @return progress as decimal (0.0 = 0%, 1.0 = 100%)
   */
  double get progressPercentage {
    if (targetValue == 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  /**
   * GET DAYS REMAINING
   * 
   * Calculates how many days are left until the target date.
   * Returns negative number if goal is overdue.
   * 
   * @return number of days remaining (negative if overdue)
   */
  int get daysRemaining {
    final now = DateTime.now();
    return targetDate.difference(now).inDays;
  }

  /**
   * CHECK IF OVERDUE
   * 
   * Determines if goal is past its deadline and still incomplete.
   * Used for displaying warning indicators and prioritizing goals.
   * 
   * @return true if overdue and incomplete, false otherwise
   */
  bool get isOverdue {
    return DateTime.now().isAfter(targetDate) && !isCompleted;
  }

  /**
   * CONVERT TO JSON
   * 
   * Serializes the goal object to JSON format for Firebase storage.
   * Handles date conversion and array serialization properly.
   */
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'targetDate': targetDate.toIso8601String(),
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'isCompleted': isCompleted,
      'userId': userId,
      'priority': priority,
      'milestones': milestones,
    };
  }

  /**
   * CREATE FROM JSON
   * 
   * Deserializes JSON data from Firebase into a Goal object.
   * Handles missing fields with sensible defaults.
   */
  factory Goal.fromJson(Map<String, dynamic> json, String id) {
    return Goal(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      createdAt: DateTime.parse(json['createdAt']),
      targetDate: DateTime.parse(json['targetDate']),
      targetValue: json['targetValue'] ?? 0,
      currentValue: json['currentValue'] ?? 0,
      unit: json['unit'] ?? 'tasks',
      isCompleted: json['isCompleted'] ?? false,
      userId: json['userId'],
      priority: json['priority'] ?? 'Medium',
      milestones: List<String>.from(json['milestones'] ?? []),
    );
  }

  /**
   * COPY WITH MODIFICATIONS
   * 
   * Creates a new Goal instance with some fields modified.
   * Useful for updating goals without mutating the original object.
   */
  Goal copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? createdAt,
    DateTime? targetDate,
    int? targetValue,
    int? currentValue,
    String? unit,
    bool? isCompleted,
    String? userId,
    String? priority,
    List<String>? milestones,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      targetDate: targetDate ?? this.targetDate,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      isCompleted: isCompleted ?? this.isCompleted,
      userId: userId ?? this.userId,
      priority: priority ?? this.priority,
      milestones: milestones ?? this.milestones,
    );
  }
}