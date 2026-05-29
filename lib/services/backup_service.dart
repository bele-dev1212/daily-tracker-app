import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'firebase_service.dart';

class BackupService {
  static Future<String> exportAllData() async {
    try {
      // Gather all user data
      final data = {
        'exportDate': DateTime.now().toIso8601String(),
        'appVersion': '1.0.0',
        'tasks': FirebaseService.getTasks().map((task) => task.toJson()).toList(),
        'habits': FirebaseService.getHabits().map((habit) => habit.toJson()).toList(),
        'moods': FirebaseService.getMoods().map((mood) => mood.toJson()).toList(),
        'goals': FirebaseService.getGoals().map((goal) => goal.toJson()).toList(),
        'timeEntries': FirebaseService.getTimeEntries().map((entry) => entry.toJson()).toList(),
        'journalEntries': FirebaseService.getJournalEntries().map((entry) => entry.toJson()).toList(),
      };

      // Convert to JSON
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);
      
      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'daily_tracker_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);
      
      return file.path;
    } catch (e) {
      throw Exception('Failed to export data: $e');
    }
  }

  static Future<void> shareBackup() async {
    try {
      final filePath = await exportAllData();
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Daily Tracker Pro - Data Backup',
        subject: 'My Daily Tracker Data',
      );
    } catch (e) {
      throw Exception('Failed to share backup: $e');
    }
  }

  static Future<Map<String, dynamic>> importData(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('Backup file not found');
      }

      final jsonString = await file.readAsString();
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Validate backup format
      if (!data.containsKey('exportDate') || !data.containsKey('tasks')) {
        throw Exception('Invalid backup file format');
      }

      return data;
    } catch (e) {
      throw Exception('Failed to import data: $e');
    }
  }

  static Future<void> restoreFromBackup(Map<String, dynamic> backupData) async {
    try {
      // This would require implementing restore methods in FirebaseService
      // For now, we'll just validate the data structure
      
      final stats = {
        'tasks': (backupData['tasks'] as List?)?.length ?? 0,
        'habits': (backupData['habits'] as List?)?.length ?? 0,
        'moods': (backupData['moods'] as List?)?.length ?? 0,
        'goals': (backupData['goals'] as List?)?.length ?? 0,
        'timeEntries': (backupData['timeEntries'] as List?)?.length ?? 0,
        'journalEntries': (backupData['journalEntries'] as List?)?.length ?? 0,
      };

      debugPrint('Backup contains: $stats');
      
      // In a real implementation, you would:
      // 1. Clear existing data (with user confirmation)
      // 2. Import each data type using Firebase service methods
      // 3. Refresh the UI
      
      throw Exception('Restore functionality not yet implemented');
    } catch (e) {
      throw Exception('Failed to restore backup: $e');
    }
  }

  static Future<String> generateDataSummary() async {
    final tasks = FirebaseService.getTasks();
    final habits = FirebaseService.getHabits();
    final moods = FirebaseService.getMoods();
    final goals = FirebaseService.getGoals();
    final timeEntries = FirebaseService.getTimeEntries();
    final journalEntries = FirebaseService.getJournalEntries();

    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final activeHabits = habits.where((h) => h.isActive).length;
    final totalTimeTracked = timeEntries.fold(0, (sum, entry) => sum + entry.duration.inMinutes);

    return '''
Daily Tracker Pro - Data Summary
Generated: ${DateTime.now().toString().split('.')[0]}

📋 Tasks: $completedTasks completed out of ${tasks.length} total
🎯 Habits: $activeHabits active habits
😊 Moods: ${moods.length} mood entries logged
🏆 Goals: ${goals.length} goals set
⏱️ Time Tracking: ${(totalTimeTracked / 60).toStringAsFixed(1)} hours tracked
📖 Journal: ${journalEntries.length} journal entries

Keep up the great work! 🌟
''';
  }
}