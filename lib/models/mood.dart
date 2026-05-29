/**
 * MOOD MODEL - DATA STRUCTURE FOR EMOTIONAL TRACKING
 * 
 * This model represents a daily mood entry for emotional awareness and tracking.
 * It helps users monitor their emotional patterns, identify triggers, and
 * understand their mental health trends over time.
 * 
 * Key Features:
 * - 5-point rating scale for mood intensity
 * - Optional notes for context and reflection
 * - Tag system for categorizing mood factors
 * - Weather and activity correlation tracking
 * - Automatic emoji and label generation
 * - Date-based organization for trend analysis
 * 
 * Data Fields:
 * - id: Unique identifier (Firebase document ID)
 * - rating: Mood intensity on 1-5 scale (1=Very Sad, 5=Very Happy)
 * - note: Optional reflection or context notes
 * - date: When the mood was recorded
 * - userId: Owner of the mood entry
 * - tags: Factors affecting mood (work, family, exercise, etc.)
 * - weather: Weather conditions (for correlation analysis)
 * - activity: What user was doing (for pattern recognition)
 * 
 * Computed Properties:
 * - moodEmoji: Visual emoji representation (😢 to 😄)
 * - moodLabel: Text description (Very Sad to Very Happy)
 * 
 * Usage:
 * Used for emotional self-awareness, mental health tracking,
 * and identifying patterns in mood changes over time.
 * 
 * Author: Daily Tracker Team
 * Version: 1.0.0 - Mood Tracking System
 */

class Mood {
  String? id;                    // Unique identifier (Firebase document ID)
  int rating;                    // Mood intensity (1-5 scale, required)
  String? note;                  // Optional reflection or context notes
  DateTime date;                 // When the mood was recorded (required)
  String? userId;                // Owner of the mood entry
  List<String> tags;             // Factors affecting mood (work, family, etc.)
  String? weather;               // Weather conditions for correlation
  String? activity;              // What user was doing during this mood

  /**
   * MOOD CONSTRUCTOR
   * 
   * Creates a new mood entry with required rating and date.
   * Other fields are optional for flexible mood tracking.
   */
  Mood({
    this.id,
    required this.rating,        // Required: 1-5 mood scale
    this.note,                   // Optional reflection notes
    required this.date,          // Required: when mood was recorded
    this.userId,                 // Set when user creates entry
    this.tags = const [],        // Default to no tags
    this.weather,                // Optional weather correlation
    this.activity,               // Optional activity correlation
  });

  /**
   * CONVERT TO JSON
   * 
   * Serializes the mood object to JSON format for Firebase storage.
   * Handles date conversion and array serialization properly.
   */
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rating': rating,
      'note': note,
      'date': date.toIso8601String(),
      'userId': userId,
      'tags': tags,
      'weather': weather,
      'activity': activity,
    };
  }

  /**
   * CREATE FROM JSON
   * 
   * Deserializes JSON data from Firebase into a Mood object.
   * Handles missing fields with sensible defaults.
   */
  factory Mood.fromJson(Map<String, dynamic> json, String id) {
    return Mood(
      id: id,
      rating: json['rating'] ?? 3,        // Default to neutral mood
      note: json['note'],
      date: DateTime.parse(json['date']),
      userId: json['userId'],
      tags: List<String>.from(json['tags'] ?? []),
      weather: json['weather'],
      activity: json['activity'],
    );
  }

  /**
   * GET MOOD EMOJI
   * 
   * Returns appropriate emoji based on mood rating for visual representation.
   * Provides immediate visual feedback for mood entries.
   * 
   * @return emoji string representing the mood level
   */
  String get moodEmoji {
    switch (rating) {
      case 1:
        return '😢';  // Very Sad
      case 2:
        return '😕';  // Sad
      case 3:
        return '😐';  // Neutral
      case 4:
        return '😊';  // Happy
      case 5:
        return '😄';  // Very Happy
      default:
        return '😐';  // Default to neutral
    }
  }

  /**
   * GET MOOD LABEL
   * 
   * Returns descriptive text label for the mood rating.
   * Useful for accessibility and detailed mood descriptions.
   * 
   * @return text description of the mood level
   */
  String get moodLabel {
    switch (rating) {
      case 1:
        return 'Very Sad';
      case 2:
        return 'Sad';
      case 3:
        return 'Neutral';
      case 4:
        return 'Happy';
      case 5:
        return 'Very Happy';
      default:
        return 'Neutral';
    }
  }
}