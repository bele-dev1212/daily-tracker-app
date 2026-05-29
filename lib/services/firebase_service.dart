import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';
import '../models/habit.dart';
import '../models/mood.dart';
import '../models/journal_entry.dart';
import '../models/goal.dart';
import '../models/time_entry.dart';
import 'local_storage_service.dart';

class FirebaseService {
  static late final FirebaseDatabase _database;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static bool _isInitialized = false;
  static bool _persistenceConfigured = false;

  // In-memory cache for fast access
  static List<Task> _cachedTasks = [];
  static List<Habit> _cachedHabits = [];
  static List<Goal> _cachedGoals = [];
  static List<Mood> _cachedMoods = [];
  static List<JournalEntry> _cachedJournalEntries = [];
  static List<TimeEntry> _cachedTimeEntries = [];
  
  // Cache status tracking
  static bool _isDataLoadedFromLocal = false;

  /**
   * INITIALIZE FIREBASE SERVICE
   * 
   * Sets up Firebase connection with optimized caching configuration:
   * - Enables offline persistence for seamless offline usage
   * - Configures 10MB cache size for storing data locally
   * - Prepares real-time database listeners
   * 
   * This method is idempotent - safe to call multiple times
   */
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize Firebase Core if not already done
      await Firebase.initializeApp();
      _database = FirebaseDatabase.instance;

      // Configure offline persistence (like Telegram's local database)
      if (!_persistenceConfigured) {
        _database.setPersistenceEnabled(true);
        _database.setPersistenceCacheSizeBytes(10000000); // 10MB cache
        _persistenceConfigured = true;
      }

      _isInitialized = true;
      print('✅ Firebase initialized successfully with caching enabled');
    } catch (e) {
      print('❌ Firebase initialization failed: $e');
      rethrow;
    }
  }

  static Future<void> forceReconnect() async {
    try {
      _database.goOffline();
      await Future.delayed(const Duration(milliseconds: 500));
      _database.goOnline();
      print('✅ Firebase reconnection completed');
    } catch (e) {
      print('❌ Firebase reconnection failed: $e');
    }
  }

  /// Force refresh all data from Firebase (like pull-to-refresh)
  static Future<void> forceRefreshFromFirebase() async {
    try {
      print('🔄 Force refreshing all data from Firebase...');
      
      // Clear local cache to force fresh data
      _isDataLoadedFromLocal = false;
      
      // Force sync with Firebase
      await _syncWithFirebase();
      
      print('✅ Force refresh completed');
    } catch (e) {
      print('❌ Force refresh failed: $e');
      // Still load from local cache if Firebase fails
      await _loadFromLocalCache();
    }
  }

  /// Clear all cached data (for logout or data reset)
  static Future<void> clearAllCache() async {
    try {
      // Clear in-memory cache
      _cachedTasks.clear();
      _cachedHabits.clear();
      _cachedGoals.clear();
      _cachedMoods.clear();
      _cachedJournalEntries.clear();
      _cachedTimeEntries.clear();
      
      // Clear local storage cache
      await LocalStorageService.clearAllCache();
      
      _isDataLoadedFromLocal = false;
      
      print('🗑️ All cache cleared');
    } catch (e) {
      print('❌ Error clearing cache: $e');
    }
  }

  static String? get currentUserId => _auth.currentUser?.uid;

  static DatabaseReference? _getUserRef(String path) {
    final userId = currentUserId;
    if (userId == null) {
      print('Warning: No authenticated user found');
      return null;
    }
    return _database.ref().child('users').child(userId).child(path);
  }

  /// TELEGRAM-LIKE CACHING SYSTEM
  /// 1. Always load from local storage first (instant display)
  /// 2. Check if sync is needed (new data or time-based)
  /// 3. Sync with Firebase only when necessary
  /// 4. Cache new data locally for future use
  static Future<void> loadUserData() async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        print('❌ No user authenticated, skipping data load');
        return;
      }

      print('🚀 TELEGRAM-LIKE LOADING: Starting for user: $userId');
      
      // STEP 1: ALWAYS LOAD FROM LOCAL CACHE FIRST (INSTANT DISPLAY)
      await _loadFromLocalCache();
      
      // STEP 2: CHECK IF WE NEED TO SYNC WITH FIREBASE
      final needsSync = LocalStorageService.needsSync() || 
                       !LocalStorageService.hasCachedData() ||
                       !_isDataLoadedFromLocal;
      
      if (needsSync) {
        print('🔄 Syncing with Firebase (new data needed)...');
        await _syncWithFirebase();
      } else {
        print('✅ Using cached data (no sync needed)');
      }
      
    } catch (e) {
      print('❌ Error in loadUserData: $e');
      // Even if Firebase fails, we still have local cache
      await _loadFromLocalCache();
    }
  }

  /// STEP 1: Load all data from local storage (like Telegram messages)
  static Future<void> _loadFromLocalCache() async {
    try {
      print('📱 Loading from local cache...');
      
      // Initialize local storage
      await LocalStorageService.initialize();
      
      // Load all cached data instantly
      _cachedTasks = LocalStorageService.getCachedTasks();
      _cachedHabits = LocalStorageService.getCachedHabits();
      _cachedGoals = LocalStorageService.getCachedGoals();
      _cachedMoods = LocalStorageService.getCachedMoods();
      _cachedJournalEntries = LocalStorageService.getCachedJournalEntries();
      _cachedTimeEntries = LocalStorageService.getCachedTimeEntries();
      
      _isDataLoadedFromLocal = true;
      
      final stats = LocalStorageService.getCacheStats();
      print('📱 LOCAL CACHE LOADED: ${stats['tasks']} tasks, ${stats['habits']} habits, ${stats['goals']} goals, ${stats['moods']} moods, ${stats['journal']} journal entries, ${stats['timeEntries']} time entries');
      
    } catch (e) {
      print('❌ Error loading from local cache: $e');
      // Initialize empty lists if cache fails
      _cachedTasks = [];
      _cachedHabits = [];
      _cachedGoals = [];
      _cachedMoods = [];
      _cachedJournalEntries = [];
      _cachedTimeEntries = [];
    }
  }

  /// STEP 2: Sync with Firebase only when needed (like Telegram sync)
  static Future<void> _syncWithFirebase() async {
    try {
      final userId = currentUserId;
      if (userId == null) return;

      print('☁️ Syncing with Firebase...');

      // Force fresh data from server
      _database.goOffline();
      await Future.delayed(Duration(milliseconds: 100));
      _database.goOnline();

      const timeout = Duration(seconds: 10);
      const maxRetries = 2;

      // Sync Tasks
      await _syncDataType<Task>(
        'tasks',
        (snapshot) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          final tasks = data.entries.map((entry) {
            return Task.fromJson(
                Map<String, dynamic>.from(entry.value), entry.key);
          }).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          
          _cachedTasks = tasks;
          LocalStorageService.cacheTasks(tasks);
          return tasks.length;
        },
        maxRetries,
        timeout,
      );

      // Sync Habits
      await _syncDataType<Habit>(
        'habits',
        (snapshot) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          final habits = data.entries.map((entry) {
            return Habit.fromJson(
                Map<String, dynamic>.from(entry.value), entry.key);
          }).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          
          _cachedHabits = habits;
          LocalStorageService.cacheHabits(habits);
          return habits.length;
        },
        maxRetries,
        timeout,
      );

      // Sync Goals
      await _syncDataType<Goal>(
        'goals',
        (snapshot) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          final goals = data.entries.map((entry) {
            return Goal.fromJson(
                Map<String, dynamic>.from(entry.value), entry.key);
          }).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          
          _cachedGoals = goals;
          LocalStorageService.cacheGoals(goals);
          return goals.length;
        },
        maxRetries,
        timeout,
      );

      // Sync Moods
      await _syncDataType<Mood>(
        'moods',
        (snapshot) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          final moods = data.entries.map((entry) {
            return Mood.fromJson(
                Map<String, dynamic>.from(entry.value), entry.key);
          }).toList()
            ..sort((a, b) => b.date.compareTo(a.date));
          
          _cachedMoods = moods;
          LocalStorageService.cacheMoods(moods);
          return moods.length;
        },
        maxRetries,
        timeout,
      );

      // Sync Journal Entries
      await _syncDataType<JournalEntry>(
        'journal',
        (snapshot) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          final entries = data.entries.map((entry) {
            return JournalEntry.fromJson(
                Map<String, dynamic>.from(entry.value), entry.key);
          }).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          
          _cachedJournalEntries = entries;
          LocalStorageService.cacheJournalEntries(entries);
          return entries.length;
        },
        maxRetries,
        timeout,
      );

      // Sync Time Entries
      await _syncDataType<TimeEntry>(
        'timeEntries',
        (snapshot) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          final entries = data.entries.map((entry) {
            return TimeEntry.fromJson(
                Map<String, dynamic>.from(entry.value), entry.key);
          }).toList()
            ..sort((a, b) => b.startTime.compareTo(a.startTime));
          
          _cachedTimeEntries = entries;
          LocalStorageService.cacheTimeEntries(entries);
          return entries.length;
        },
        maxRetries,
        timeout,
      );

      print('✅ FIREBASE SYNC COMPLETE - All data cached locally');

    } catch (e) {
      print('❌ Firebase sync failed: $e');
      // Don't throw error - we still have local cache
    }
  }

  /// Helper method to sync specific data types with retry logic
  static Future<void> _syncDataType<T>(
    String dataType,
    int Function(DataSnapshot) processSnapshot,
    int maxRetries,
    Duration timeout,
  ) async {
    final userId = currentUserId;
    if (userId == null) return;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        final snapshot = await _database
            .ref()
            .child('users')
            .child(userId)
            .child(dataType)
            .get()
            .timeout(timeout);

        if (snapshot.exists) {
          final count = processSnapshot(snapshot);
          print('✅ Synced $count $dataType from Firebase');
        } else {
          print('📭 No $dataType found in Firebase');
        }
        return; // Success, exit retry loop
        
      } catch (e) {
        print('⚠️ Failed to sync $dataType (attempt $attempt): $e');
        if (attempt < maxRetries) {
          await Future.delayed(Duration(seconds: attempt)); // Exponential backoff
        }
      }
    }
  }

  // TELEGRAM-LIKE GETTER METHODS - Always return cached data
  static List<Task> getTasks() => List.from(_cachedTasks);
  static List<Habit> getHabits() => List.from(_cachedHabits);
  static List<Mood> getMoods() => List.from(_cachedMoods);
  static List<JournalEntry> getJournalEntries() => List.from(_cachedJournalEntries);
  static List<Goal> getGoals() => List.from(_cachedGoals);
  static List<TimeEntry> getTimeEntries() => List.from(_cachedTimeEntries);

  static Map<String, dynamic> getAnalytics() {
    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

      int completedTasksThisWeek = _cachedTasks
          .where(
              (task) => task.isCompleted && task.createdAt.isAfter(startOfWeek))
          .length;

      int totalTasks = _cachedTasks.length;
      int totalHabits = _cachedHabits.length;
      int activeStreaks =
          _cachedHabits.where((habit) => habit.getStreak() > 0).length;

      double averageMood = 3.0;
      if (_cachedMoods.isNotEmpty) {
        averageMood = _cachedMoods
                .map((mood) => mood.rating)
                .reduce((a, b) => a + b) /
            _cachedMoods.length;
      }

      return {
        'completedTasksThisWeek': completedTasksThisWeek,
        'totalTasks': totalTasks,
        'totalHabits': totalHabits,
        'activeStreaks': activeStreaks,
        'averageMood': averageMood,
      };
    } catch (e) {
      print('Error calculating analytics: $e');
      return {
        'completedTasksThisWeek': 0,
        'totalTasks': 0,
        'totalHabits': 0,
        'activeStreaks': 0,
        'averageMood': 3.0,
      };
    }
  }

  // CRUD OPERATIONS WITH TELEGRAM-LIKE CACHING

  static Future<void> addTask(Task task) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final ref = _getUserRef('tasks')?.push();
      if (ref == null) throw Exception('Failed to get database reference');

      task.id = ref.key;
      task.userId = userId;

      // STEP 1: Add to in-memory cache first (instant UI update)
      _cachedTasks.insert(0, task);

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheTasks(_cachedTasks);

      // STEP 3: Save to Firebase
      try {
        await ref.set(task.toJson()).timeout(const Duration(seconds: 10));
        print('✅ Task added: ${task.title} (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase add failed: $e');
        // Remove from cache if Firebase fails
        _cachedTasks.removeWhere((t) => t.id == task.id);
        await LocalStorageService.cacheTasks(_cachedTasks);
        rethrow;
      }
    } catch (e) {
      print('❌ Error adding task: $e');
      rethrow;
    }
  }

  static Future<void> updateTask(Task task) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Optimistically update in-memory cache first (instant UI update)
      final index = _cachedTasks.indexWhere((t) => t.id == task.id);
      Task? originalTask;
      if (index != -1) {
        originalTask = _cachedTasks[index];
        _cachedTasks[index] = task;
      }

      // STEP 2: Update local storage cache (like Telegram)
      await LocalStorageService.cacheTasks(_cachedTasks);

      // STEP 3: Save to Firebase with timeout and error handling
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('tasks')
            .child(task.id!)
            .update(task.toJson())
            .timeout(const Duration(seconds: 10));
        
        print('✅ Task updated: ${task.title} (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase update failed: $e');
        // Revert in-memory cache if Firebase update failed
        if (originalTask != null && index != -1) {
          _cachedTasks[index] = originalTask;
          // Also revert local storage
          await LocalStorageService.cacheTasks(_cachedTasks);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error updating task: $e');
      rethrow;
    }
  }

  static Future<void> deleteTask(String taskId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Remove from in-memory cache first (instant UI update)
      final taskIndex = _cachedTasks.indexWhere((t) => t.id == taskId);
      Task? removedTask;
      if (taskIndex != -1) {
        removedTask = _cachedTasks.removeAt(taskIndex);
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheTasks(_cachedTasks);

      // STEP 3: Delete from Firebase
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('tasks')
            .child(taskId)
            .remove()
            .timeout(const Duration(seconds: 10));
        
        print('✅ Task deleted (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase delete failed: $e');
        // Restore task if Firebase delete failed
        if (removedTask != null) {
          _cachedTasks.insert(taskIndex, removedTask);
          await LocalStorageService.cacheTasks(_cachedTasks);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error deleting task: $e');
      rethrow;
    }
  }

  // Similar methods for other data types (Habits, Goals, etc.)
  static Future<void> addHabit(Habit habit) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final ref = _getUserRef('habits')?.push();
      if (ref == null) throw Exception('Failed to get database reference');

      habit.id = ref.key;
      habit.userId = userId;

      _cachedHabits.insert(0, habit);
      await LocalStorageService.cacheHabits(_cachedHabits);

      try {
        await ref.set(habit.toJson()).timeout(const Duration(seconds: 10));
        print('✅ Habit added: ${habit.title}');
      } catch (e) {
        _cachedHabits.removeWhere((h) => h.id == habit.id);
        await LocalStorageService.cacheHabits(_cachedHabits);
        rethrow;
      }
    } catch (e) {
      print('❌ Error adding habit: $e');
      rethrow;
    }
  }

  static Future<void> updateHabit(Habit habit) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final index = _cachedHabits.indexWhere((h) => h.id == habit.id);
      Habit? originalHabit;
      if (index != -1) {
        originalHabit = _cachedHabits[index];
        _cachedHabits[index] = habit;
      }

      await LocalStorageService.cacheHabits(_cachedHabits);

      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('habits')
            .child(habit.id!)
            .update(habit.toJson())
            .timeout(const Duration(seconds: 10));
        
        print('✅ Habit updated: ${habit.title}');
      } catch (e) {
        if (originalHabit != null && index != -1) {
          _cachedHabits[index] = originalHabit;
          await LocalStorageService.cacheHabits(_cachedHabits);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error updating habit: $e');
      rethrow;
    }
  }

  static Future<void> addMood(Mood mood) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final ref = _getUserRef('moods')?.push();
      if (ref == null) throw Exception('Failed to get database reference');

      mood.id = ref.key;
      mood.userId = userId;

      _cachedMoods.insert(0, mood);
      await LocalStorageService.cacheMoods(_cachedMoods);

      try {
        await ref.set(mood.toJson()).timeout(const Duration(seconds: 10));
        print('✅ Mood added');
      } catch (e) {
        _cachedMoods.removeWhere((m) => m.id == mood.id);
        await LocalStorageService.cacheMoods(_cachedMoods);
        rethrow;
      }
    } catch (e) {
      print('❌ Error adding mood: $e');
      rethrow;
    }
  }

  static Future<void> addJournalEntry(JournalEntry entry) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final ref = _getUserRef('journal')?.push();
      if (ref == null) throw Exception('Failed to get database reference');

      entry.id = ref.key;
      entry.userId = userId;

      _cachedJournalEntries.insert(0, entry);
      await LocalStorageService.cacheJournalEntries(_cachedJournalEntries);

      try {
        await ref.set(entry.toJson()).timeout(const Duration(seconds: 10));
        print('✅ Journal entry added: ${entry.title}');
      } catch (e) {
        _cachedJournalEntries.removeWhere((j) => j.id == entry.id);
        await LocalStorageService.cacheJournalEntries(_cachedJournalEntries);
        rethrow;
      }
    } catch (e) {
      print('❌ Error adding journal entry: $e');
      rethrow;
    }
  }

  static Future<void> addGoal(Goal goal) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final ref = _getUserRef('goals')?.push();
      if (ref == null) throw Exception('Failed to get database reference');

      goal.id = ref.key;
      goal.userId = userId;

      _cachedGoals.insert(0, goal);
      await LocalStorageService.cacheGoals(_cachedGoals);

      try {
        await ref.set(goal.toJson()).timeout(const Duration(seconds: 10));
        print('✅ Goal added: ${goal.title}');
      } catch (e) {
        _cachedGoals.removeWhere((g) => g.id == goal.id);
        await LocalStorageService.cacheGoals(_cachedGoals);
        rethrow;
      }
    } catch (e) {
      print('❌ Error adding goal: $e');
      rethrow;
    }
  }

  static Future<void> updateGoal(Goal goal) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final index = _cachedGoals.indexWhere((g) => g.id == goal.id);
      Goal? originalGoal;
      if (index != -1) {
        originalGoal = _cachedGoals[index];
        _cachedGoals[index] = goal;
      }

      await LocalStorageService.cacheGoals(_cachedGoals);

      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('goals')
            .child(goal.id!)
            .update(goal.toJson())
            .timeout(const Duration(seconds: 10));
        
        print('✅ Goal updated: ${goal.title}');
      } catch (e) {
        if (originalGoal != null && index != -1) {
          _cachedGoals[index] = originalGoal;
          await LocalStorageService.cacheGoals(_cachedGoals);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error updating goal: $e');
      rethrow;
    }
  }

  // Connection testing
  static Future<void> testConnection() async {
    try {
      print('🔍 Testing Firebase connection...');
      final ref = _database.ref().child('.info/connected');
      final snapshot = await ref.get().timeout(const Duration(seconds: 5));
      
      if (snapshot.exists && snapshot.value == true) {
        print('✅ Firebase connection: ONLINE');
      } else {
        print('❌ Firebase connection: OFFLINE');
      }
    } catch (e) {
      print('❌ Firebase connection test failed: $e');
    }
  }

  // MISSING METHODS - Adding all required CRUD operations

  static Future<void> deleteGoal(String goalId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Remove from in-memory cache first (instant UI update)
      final goalIndex = _cachedGoals.indexWhere((g) => g.id == goalId);
      Goal? removedGoal;
      if (goalIndex != -1) {
        removedGoal = _cachedGoals.removeAt(goalIndex);
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheGoals(_cachedGoals);

      // STEP 3: Delete from Firebase
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('goals')
            .child(goalId)
            .remove()
            .timeout(const Duration(seconds: 10));
        
        print('✅ Goal deleted (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase delete failed: $e');
        // Restore goal if Firebase delete failed
        if (removedGoal != null) {
          _cachedGoals.insert(goalIndex, removedGoal);
          await LocalStorageService.cacheGoals(_cachedGoals);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error deleting goal: $e');
      rethrow;
    }
  }

  static Future<void> deleteHabit(String habitId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Remove from in-memory cache first (instant UI update)
      final habitIndex = _cachedHabits.indexWhere((h) => h.id == habitId);
      Habit? removedHabit;
      if (habitIndex != -1) {
        removedHabit = _cachedHabits.removeAt(habitIndex);
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheHabits(_cachedHabits);

      // STEP 3: Delete from Firebase
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('habits')
            .child(habitId)
            .remove()
            .timeout(const Duration(seconds: 10));
        
        print('✅ Habit deleted (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase delete failed: $e');
        // Restore habit if Firebase delete failed
        if (removedHabit != null) {
          _cachedHabits.insert(habitIndex, removedHabit);
          await LocalStorageService.cacheHabits(_cachedHabits);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error deleting habit: $e');
      rethrow;
    }
  }

  static Future<void> toggleHabitCompletion(String habitId, String dateString) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // Find the habit in cache
      final habitIndex = _cachedHabits.indexWhere((h) => h.id == habitId);
      if (habitIndex == -1) throw Exception('Habit not found');

      final habit = _cachedHabits[habitIndex];
      final completedDates = List<String>.from(habit.completedDates);

      // Toggle completion for the date
      if (completedDates.contains(dateString)) {
        completedDates.remove(dateString);
      } else {
        completedDates.add(dateString);
      }

      // Create updated habit
      final updatedHabit = habit.copyWith(completedDates: completedDates);

      // Update using existing updateHabit method
      await updateHabit(updatedHabit);

      print('✅ Habit completion toggled for $dateString');
    } catch (e) {
      print('❌ Error toggling habit completion: $e');
      rethrow;
    }
  }

  static Future<void> updateJournalEntry(JournalEntry entry) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Optimistically update in-memory cache first (instant UI update)
      final index = _cachedJournalEntries.indexWhere((j) => j.id == entry.id);
      JournalEntry? originalEntry;
      if (index != -1) {
        originalEntry = _cachedJournalEntries[index];
        _cachedJournalEntries[index] = entry;
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheJournalEntries(_cachedJournalEntries);

      // STEP 3: Save to Firebase with timeout and error handling
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('journal')
            .child(entry.id!)
            .update(entry.toJson())
            .timeout(const Duration(seconds: 10));
        
        print('✅ Journal entry updated: ${entry.title}');
      } catch (e) {
        print('❌ Firebase update failed: $e');
        // Revert in-memory cache if Firebase update failed
        if (originalEntry != null && index != -1) {
          _cachedJournalEntries[index] = originalEntry;
          // Also revert local storage
          await LocalStorageService.cacheJournalEntries(_cachedJournalEntries);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error updating journal entry: $e');
      rethrow;
    }
  }

  static Future<void> deleteJournalEntry(String entryId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Remove from in-memory cache first (instant UI update)
      final entryIndex = _cachedJournalEntries.indexWhere((j) => j.id == entryId);
      JournalEntry? removedEntry;
      if (entryIndex != -1) {
        removedEntry = _cachedJournalEntries.removeAt(entryIndex);
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheJournalEntries(_cachedJournalEntries);

      // STEP 3: Delete from Firebase
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('journal')
            .child(entryId)
            .remove()
            .timeout(const Duration(seconds: 10));
        
        print('✅ Journal entry deleted (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase delete failed: $e');
        // Restore entry if Firebase delete failed
        if (removedEntry != null) {
          _cachedJournalEntries.insert(entryIndex, removedEntry);
          await LocalStorageService.cacheJournalEntries(_cachedJournalEntries);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error deleting journal entry: $e');
      rethrow;
    }
  }

  static Future<void> addTimeEntry(TimeEntry entry) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      final ref = _getUserRef('timeEntries')?.push();
      if (ref == null) throw Exception('Failed to get database reference');

      entry.id = ref.key;
      entry.userId = userId;

      // STEP 1: Add to in-memory cache first (instant UI update)
      _cachedTimeEntries.insert(0, entry);

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheTimeEntries(_cachedTimeEntries);

      // STEP 3: Save to Firebase
      try {
        await ref.set(entry.toJson()).timeout(const Duration(seconds: 10));
        print('✅ Time entry added (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase add failed: $e');
        // Remove from cache if Firebase fails
        _cachedTimeEntries.removeWhere((t) => t.id == entry.id);
        await LocalStorageService.cacheTimeEntries(_cachedTimeEntries);
        rethrow;
      }
    } catch (e) {
      print('❌ Error adding time entry: $e');
      rethrow;
    }
  }

  static Future<void> updateTimeEntry(TimeEntry entry) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Optimistically update in-memory cache first (instant UI update)
      final index = _cachedTimeEntries.indexWhere((t) => t.id == entry.id);
      TimeEntry? originalEntry;
      if (index != -1) {
        originalEntry = _cachedTimeEntries[index];
        _cachedTimeEntries[index] = entry;
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheTimeEntries(_cachedTimeEntries);

      // STEP 3: Save to Firebase with timeout and error handling
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('timeEntries')
            .child(entry.id!)
            .update(entry.toJson())
            .timeout(const Duration(seconds: 10));
        
        print('✅ Time entry updated (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase update failed: $e');
        // Revert in-memory cache if Firebase update failed
        if (originalEntry != null && index != -1) {
          _cachedTimeEntries[index] = originalEntry;
          // Also revert local storage
          await LocalStorageService.cacheTimeEntries(_cachedTimeEntries);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error updating time entry: $e');
      rethrow;
    }
  }

  // Additional utility methods for better functionality
  static Future<void> deleteTimeEntry(String entryId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Remove from in-memory cache first (instant UI update)
      final entryIndex = _cachedTimeEntries.indexWhere((t) => t.id == entryId);
      TimeEntry? removedEntry;
      if (entryIndex != -1) {
        removedEntry = _cachedTimeEntries.removeAt(entryIndex);
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheTimeEntries(_cachedTimeEntries);

      // STEP 3: Delete from Firebase
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('timeEntries')
            .child(entryId)
            .remove()
            .timeout(const Duration(seconds: 10));
        
        print('✅ Time entry deleted (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase delete failed: $e');
        // Restore entry if Firebase delete failed
        if (removedEntry != null) {
          _cachedTimeEntries.insert(entryIndex, removedEntry);
          await LocalStorageService.cacheTimeEntries(_cachedTimeEntries);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error deleting time entry: $e');
      rethrow;
    }
  }

  static Future<void> deleteMood(String moodId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not authenticated');

      // STEP 1: Remove from in-memory cache first (instant UI update)
      final moodIndex = _cachedMoods.indexWhere((m) => m.id == moodId);
      Mood? removedMood;
      if (moodIndex != -1) {
        removedMood = _cachedMoods.removeAt(moodIndex);
      }

      // STEP 2: Update local storage cache
      await LocalStorageService.cacheMoods(_cachedMoods);

      // STEP 3: Delete from Firebase
      try {
        await _database
            .ref()
            .child('users')
            .child(userId)
            .child('moods')
            .child(moodId)
            .remove()
            .timeout(const Duration(seconds: 10));
        
        print('✅ Mood deleted (cached locally + synced to Firebase)');
      } catch (e) {
        print('❌ Firebase delete failed: $e');
        // Restore mood if Firebase delete failed
        if (removedMood != null) {
          _cachedMoods.insert(moodIndex, removedMood);
          await LocalStorageService.cacheMoods(_cachedMoods);
        }
        rethrow;
      }
    } catch (e) {
      print('❌ Error deleting mood: $e');
      rethrow;
    }
  }

  // Cache status and debugging methods
  static Map<String, int> getCacheStatus() {
    return {
      'tasks': _cachedTasks.length,
      'habits': _cachedHabits.length,
      'goals': _cachedGoals.length,
      'moods': _cachedMoods.length,
      'journal': _cachedJournalEntries.length,
      'timeEntries': _cachedTimeEntries.length,
    };
  }

  static bool get hasLocalData => _isDataLoadedFromLocal;

  static Future<void> refreshCache() async {
    print('🔄 Refreshing cache...');
    await forceRefreshFromFirebase();
  }
}
