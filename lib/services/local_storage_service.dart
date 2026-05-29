import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/habit.dart';
import '../models/goal.dart';
import '../models/mood.dart';
import '../models/journal_entry.dart';
import '../models/time_entry.dart';

class LocalStorageService {
  static SharedPreferences? _prefs;
  
  // Storage keys
  static const String _tasksKey = 'cached_tasks';
  static const String _habitsKey = 'cached_habits';
  static const String _goalsKey = 'cached_goals';
  static const String _moodsKey = 'cached_moods';
  static const String _journalKey = 'cached_journal';
  static const String _timeEntriesKey = 'cached_time_entries';
  static const String _lastSyncKey = 'last_sync_timestamp';
  static const String _userIdKey = 'cached_user_id';

  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ==================== TASKS CACHING ====================
  
  static Future<void> cacheTasks(List<Task> tasks) async {
    await initialize();
    final tasksJson = tasks.map((task) => task.toJson()).toList();
    await _prefs!.setString(_tasksKey, jsonEncode(tasksJson));
    await _updateLastSync();
    print('✅ Cached ${tasks.length} tasks locally');
  }

  static List<Task> getCachedTasks() {
    if (_prefs == null) return [];
    
    final tasksString = _prefs!.getString(_tasksKey);
    if (tasksString == null) return [];
    
    try {
      final List<dynamic> tasksJson = jsonDecode(tasksString);
      final tasks = tasksJson.map((json) => Task.fromJson(json, json['id'] ?? '')).toList();
      print('📱 Loaded ${tasks.length} tasks from local cache');
      return tasks;
    } catch (e) {
      print('❌ Error loading cached tasks: $e');
      return [];
    }
  }

  // ==================== HABITS CACHING ====================
  
  static Future<void> cacheHabits(List<Habit> habits) async {
    await initialize();
    final habitsJson = habits.map((habit) => habit.toJson()).toList();
    await _prefs!.setString(_habitsKey, jsonEncode(habitsJson));
    await _updateLastSync();
    print('✅ Cached ${habits.length} habits locally');
  }

  static List<Habit> getCachedHabits() {
    if (_prefs == null) return [];
    
    final habitsString = _prefs!.getString(_habitsKey);
    if (habitsString == null) return [];
    
    try {
      final List<dynamic> habitsJson = jsonDecode(habitsString);
      final habits = habitsJson.map((json) => Habit.fromJson(json, json['id'] ?? '')).toList();
      print('📱 Loaded ${habits.length} habits from local cache');
      return habits;
    } catch (e) {
      print('❌ Error loading cached habits: $e');
      return [];
    }
  }

  // ==================== GOALS CACHING ====================
  
  static Future<void> cacheGoals(List<Goal> goals) async {
    await initialize();
    final goalsJson = goals.map((goal) => goal.toJson()).toList();
    await _prefs!.setString(_goalsKey, jsonEncode(goalsJson));
    await _updateLastSync();
    print('✅ Cached ${goals.length} goals locally');
  }

  static List<Goal> getCachedGoals() {
    if (_prefs == null) return [];
    
    final goalsString = _prefs!.getString(_goalsKey);
    if (goalsString == null) return [];
    
    try {
      final List<dynamic> goalsJson = jsonDecode(goalsString);
      final goals = goalsJson.map((json) => Goal.fromJson(json, json['id'] ?? '')).toList();
      print('📱 Loaded ${goals.length} goals from local cache');
      return goals;
    } catch (e) {
      print('❌ Error loading cached goals: $e');
      return [];
    }
  }

  // ==================== MOODS CACHING ====================
  
  static Future<void> cacheMoods(List<Mood> moods) async {
    await initialize();
    final moodsJson = moods.map((mood) => mood.toJson()).toList();
    await _prefs!.setString(_moodsKey, jsonEncode(moodsJson));
    await _updateLastSync();
    print('✅ Cached ${moods.length} moods locally');
  }

  static List<Mood> getCachedMoods() {
    if (_prefs == null) return [];
    
    final moodsString = _prefs!.getString(_moodsKey);
    if (moodsString == null) return [];
    
    try {
      final List<dynamic> moodsJson = jsonDecode(moodsString);
      final moods = moodsJson.map((json) => Mood.fromJson(json, json['id'] ?? '')).toList();
      print('📱 Loaded ${moods.length} moods from local cache');
      return moods;
    } catch (e) {
      print('❌ Error loading cached moods: $e');
      return [];
    }
  }

  // ==================== JOURNAL CACHING ====================
  
  static Future<void> cacheJournalEntries(List<JournalEntry> entries) async {
    await initialize();
    final entriesJson = entries.map((entry) => entry.toJson()).toList();
    await _prefs!.setString(_journalKey, jsonEncode(entriesJson));
    await _updateLastSync();
    print('✅ Cached ${entries.length} journal entries locally');
  }

  static List<JournalEntry> getCachedJournalEntries() {
    if (_prefs == null) return [];
    
    final entriesString = _prefs!.getString(_journalKey);
    if (entriesString == null) return [];
    
    try {
      final List<dynamic> entriesJson = jsonDecode(entriesString);
      final entries = entriesJson.map((json) => JournalEntry.fromJson(json, json['id'] ?? '')).toList();
      print('📱 Loaded ${entries.length} journal entries from local cache');
      return entries;
    } catch (e) {
      print('❌ Error loading cached journal entries: $e');
      return [];
    }
  }

  // ==================== TIME ENTRIES CACHING ====================
  
  static Future<void> cacheTimeEntries(List<TimeEntry> entries) async {
    await initialize();
    final entriesJson = entries.map((entry) => entry.toJson()).toList();
    await _prefs!.setString(_timeEntriesKey, jsonEncode(entriesJson));
    await _updateLastSync();
    print('✅ Cached ${entries.length} time entries locally');
  }

  static List<TimeEntry> getCachedTimeEntries() {
    if (_prefs == null) return [];
    
    final entriesString = _prefs!.getString(_timeEntriesKey);
    if (entriesString == null) return [];
    
    try {
      final List<dynamic> entriesJson = jsonDecode(entriesString);
      final entries = entriesJson.map((json) => TimeEntry.fromJson(json, json['id'] ?? '')).toList();
      print('📱 Loaded ${entries.length} time entries from local cache');
      return entries;
    } catch (e) {
      print('❌ Error loading cached time entries: $e');
      return [];
    }
  }

  // ==================== SYNC MANAGEMENT ====================
  
  static Future<void> _updateLastSync() async {
    await initialize();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await _prefs!.setInt(_lastSyncKey, timestamp);
  }

  static DateTime? getLastSyncTime() {
    if (_prefs == null) return null;
    
    final timestamp = _prefs!.getInt(_lastSyncKey);
    if (timestamp == null) return null;
    
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  static bool needsSync() {
    final lastSync = getLastSyncTime();
    if (lastSync == null) return true;
    
    // Sync if last sync was more than 5 minutes ago
    final now = DateTime.now();
    final difference = now.difference(lastSync);
    return difference.inMinutes > 5;
  }

  // ==================== USER MANAGEMENT ====================
  
  static Future<void> cacheUserId(String userId) async {
    await initialize();
    await _prefs!.setString(_userIdKey, userId);
  }

  static String? getCachedUserId() {
    if (_prefs == null) return null;
    return _prefs!.getString(_userIdKey);
  }

  // ==================== CACHE MANAGEMENT ====================
  
  static Future<void> clearAllCache() async {
    await initialize();
    await _prefs!.remove(_tasksKey);
    await _prefs!.remove(_habitsKey);
    await _prefs!.remove(_goalsKey);
    await _prefs!.remove(_moodsKey);
    await _prefs!.remove(_journalKey);
    await _prefs!.remove(_timeEntriesKey);
    await _prefs!.remove(_lastSyncKey);
    await _prefs!.remove(_userIdKey);
    print('🗑️ Cleared all local cache');
  }

  static Future<void> clearUserCache() async {
    await clearAllCache();
  }

  // ==================== CACHE STATUS ====================
  
  static bool hasCachedData() {
    if (_prefs == null) return false;
    
    return _prefs!.containsKey(_tasksKey) ||
           _prefs!.containsKey(_habitsKey) ||
           _prefs!.containsKey(_goalsKey) ||
           _prefs!.containsKey(_moodsKey) ||
           _prefs!.containsKey(_journalKey) ||
           _prefs!.containsKey(_timeEntriesKey);
  }

  static Map<String, int> getCacheStats() {
    return {
      'tasks': getCachedTasks().length,
      'habits': getCachedHabits().length,
      'goals': getCachedGoals().length,
      'moods': getCachedMoods().length,
      'journal': getCachedJournalEntries().length,
      'timeEntries': getCachedTimeEntries().length,
    };
  }
}