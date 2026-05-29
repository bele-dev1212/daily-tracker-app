/**
 * HOME SCREEN - MAIN DASHBOARD OF DAILY TRACKER PRO
 * 
 * This is the primary screen users see after authentication. It provides a comprehensive
 * dashboard for managing daily tasks, habits, moods, and quick actions.
 * 
 * Key Features:
 * - Tabbed interface for Tasks, Habits, Moods, and Quick Actions
 * - Real-time data loading with Telegram-like caching
 * - Beautiful animated hamburger menu with glassmorphism effects
 * - Search functionality across all data types
 * - Quick stats cards showing progress and achievements
 * - Floating action buttons for quick data entry
 * - Loading states and offline indicators
 * - Pull-to-refresh functionality
 * 
 * UI Components:
 * - Custom AppBar with animated hamburger menu
 * - TabController for smooth navigation between sections
 * - Loading overlays for better user experience
 * - Search bar with real-time filtering
 * - Quick stats cards with progress indicators
 * 
 * Data Management:
 * - Loads data instantly from local cache (Telegram-like)
 * - Background sync with Firebase for real-time updates
 * - Optimistic updates with rollback on failure
 * - Connection status monitoring and offline indicators
 * 
 * Author: Daily Tracker Team
 * Version: 3.0.0 - Enhanced Dashboard with Caching
 */

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../services/pref_service.dart';
import '../models/task.dart';
import '../models/habit.dart';
import '../models/mood.dart';
import '../widgets/task_card.dart';
import '../widgets/habit_card.dart';
import '../widgets/mood_selector.dart';
import '../widgets/quick_stats_card.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/quick_actions_widget.dart';
import '../main.dart';
import 'stats_screen.dart';
import 'journal_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'time_tracking_screen.dart';
import 'calendar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // Tab controller for main navigation (Tasks, Habits, Moods, Quick Actions)
  late TabController _tabController;
  
  // Text controllers for input fields
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _habitController = TextEditingController();

  // Category selection for tasks and habits
  String _selectedCategory = 'General';
  String _selectedHabitCategory = 'Health';
  final List<String> _taskCategories = [
    'General',
    'Work',
    'Personal',
    'Health',
    'Shopping'
  ];
  final List<String> _habitCategories = [
    'Health',
    'Productivity',
    'Fitness',
    'Learning',
    'Mindfulness'
  ];

  // Mood tracking state
  int _selectedMoodRating = 3;
  String _moodNote = '';

  // Loading states for different operations
  bool _isLoading = false;        // Overall screen loading
  bool _isTaskLoading = false;    // Task operations loading
  bool _isHabitLoading = false;   // Habit operations loading
  bool _isMoodLoading = false;    // Mood operations loading
  bool _isConnected = true;       // Network connection status

  // Search functionality
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize tab controller with 4 tabs
    _tabController = TabController(length: 4, vsync: this);

    // Add listener to update FAB visibility when tab changes
    _tabController.addListener(() {
      if (mounted) {
        setState(() {}); // Refresh to show/hide FAB based on current tab
      }
    });

    // Load user data immediately when screen initializes
    // This uses the Telegram-like caching system for instant loading
    _loadUserData();
  }

  /**
   * LOAD USER DATA WITH TELEGRAM-LIKE CACHING
   * 
   * Loads user data using the caching system:
   * 1. First loads from local cache (instant)
   * 2. Then syncs with Firebase in background
   * 3. Updates UI when new data arrives
   * 
   * Handles connection errors gracefully and shows offline indicators.
   */
  Future<void> _loadUserData() async {
    if (_isLoading) return; // Prevent multiple simultaneous loads

    setState(() => _isLoading = true);

    try {
      // Load data using Telegram-like caching system
      await FirebaseService.loadUserData();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isConnected = true;
        });
      }
    } catch (e) {
      print('Error loading user data in home screen: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isConnected = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load data: ${e.toString()}'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _loadUserData,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _taskController.dispose();
    _habitController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// CRAZY ATTRACTIVE HAMBURGER DROPDOWN MENU 🔥
  void _showCustomMenu(BuildContext context, bool isDark) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation1, animation2) {
        return Container();
      },
      transitionBuilder: (context, animation1, animation2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: const Offset(0, 0),
          ).animate(CurvedAnimation(
            parent: animation1,
            curve: Curves.elasticOut,
          )),
          child: FadeTransition(
            opacity: animation1,
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.only(top: 80, left: 20, right: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF667eea),
                      const Color(0xFF764ba2),
                      const Color(0xFFf093fb),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(Icons.menu, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Quick Menu',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Choose your destination ✨',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Menu Items
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildAnimatedMenuItem(
                            icon: Icons.analytics_rounded,
                            title: 'Analytics',
                            subtitle: 'View your progress',
                            gradient: [Colors.blue.shade400, Colors.cyan.shade400],
                            delay: 100,
                            onTap: () {
                              Navigator.pop(context);
                              _handleMenuAction('analytics', isDark);
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAnimatedMenuItem(
                            icon: Icons.book_rounded,
                            title: 'Journal',
                            subtitle: 'Write your thoughts',
                            gradient: [Colors.green.shade400, Colors.teal.shade400],
                            delay: 200,
                            onTap: () {
                              Navigator.pop(context);
                              _handleMenuAction('journal', isDark);
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAnimatedMenuItem(
                            icon: Icons.settings_rounded,
                            title: 'Settings',
                            subtitle: 'Customize your app',
                            gradient: [Colors.purple.shade400, Colors.pink.shade400],
                            delay: 300,
                            onTap: () {
                              Navigator.pop(context);
                              _handleMenuAction('settings', isDark);
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAnimatedMenuItem(
                            icon: Icons.timer_rounded,
                            title: 'Time Tracking',
                            subtitle: 'Track your time',
                            gradient: [Colors.orange.shade400, Colors.red.shade400],
                            delay: 400,
                            onTap: () {
                              Navigator.pop(context);
                              _handleMenuAction('time_tracking', isDark);
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildAnimatedMenuItem(
                            icon: Icons.calendar_today_rounded,
                            title: 'Calendar',
                            subtitle: 'View your schedule',
                            gradient: [Colors.indigo.shade400, Colors.blue.shade400],
                            delay: 500,
                            onTap: () {
                              Navigator.pop(context);
                              _handleMenuAction('calendar', isDark);
                            },
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Bottom Actions
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildBottomAction(
                              icon: isDark ? Icons.light_mode : Icons.dark_mode,
                              label: isDark ? 'Light' : 'Dark',
                              onTap: () {
                                Navigator.pop(context);
                                _handleMenuAction('theme', isDark);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildBottomAction(
                              icon: Icons.refresh_rounded,
                              label: 'Refresh',
                              onTap: () {
                                Navigator.pop(context);
                                _handleMenuAction('refresh', isDark);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildBottomAction(
                              icon: Icons.logout_rounded,
                              label: 'Logout',
                              color: Colors.red.shade400,
                              onTap: () {
                                Navigator.pop(context);
                                _handleMenuAction('logout', isDark);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required int delay,
    required VoidCallback onTap,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradient),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: gradient.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: color ?? Colors.white, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: color ?? Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuAction(String action, bool isDark) async {
    switch (action) {
      case 'analytics':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StatsScreen()),
        );
        break;
      case 'journal':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const JournalScreen()),
        );
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
      case 'time_tracking':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const TimeTrackingScreen()),
        );
        break;
      case 'calendar':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CalendarScreen()),
        );
        break;
      case 'theme':
        final bool newMode = !isDark;
        themeNotifier.value = newMode ? ThemeMode.dark : ThemeMode.light;
        await PrefService.saveTheme(newMode);
        break;
      case 'refresh':
        await FirebaseService.forceRefreshFromFirebase();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data refreshed from server')),
        );
        break;
      case 'test_connection':
        await FirebaseService.testConnection();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Check console for connection test results')),
        );
        break;
      case 'logout':
        await FirebaseService.clearAllCache(); // Clear all cached data
        await FirebaseAuth.instance.signOut();
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => LoginScreen()),
            (route) => false,
          );
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return LoadingOverlay(
        isLoading: _isTaskLoading || _isHabitLoading || _isMoodLoading,
        message: _isTaskLoading
            ? 'Updating task...'
            : _isHabitLoading
                ? 'Updating habit...'
                : 'Saving mood...',
        child: Scaffold(
          appBar: AppBar(
            leading: Builder(
              builder: (context) => GestureDetector(
                onTap: () => _showCustomMenu(context, isDark),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.3),
                        Colors.white.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
                ),
              ),
            ),
            title: Text(
              "Daily Tracker Pro",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            actions: [
              // Connection status indicator
              if (!_isConnected)
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wifi_off, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Offline',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.dashboard), text: "Dashboard"),
                Tab(icon: Icon(Icons.task_alt), text: "Tasks"),
                Tab(icon: Icon(Icons.track_changes), text: "Habits"),
                Tab(icon: Icon(Icons.mood), text: "Mood"),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildDashboardTab(),
              _buildTasksTab(),
              _buildHabitsTab(),
              _buildMoodTab(),
            ],
          ),
          floatingActionButton: _buildFloatingActionButton(),
        ));
  }

  // Dashboard Tab
  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeCard(),
          const SizedBox(height: 16),
          _buildQuickStatsRow(),
          const SizedBox(height: 16),
          const QuickActionsWidget(),
          const SizedBox(height: 16),
          _buildTodayOverview(),
          const SizedBox(height: 16),
          _buildRecentActivity(),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    // Get real data from Firebase service
    final List<Task> tasks = FirebaseService.getTasks();
    final List<Habit> habits = FirebaseService.getHabits();
    final List<Mood> moods = FirebaseService.getMoods();

    // Calculate today's stats
    final DateTime today = DateTime.now();
    final String todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    // Tasks stats
    final int totalTasks = tasks.length;
    final int completedTasks = tasks.where((task) => task.isCompleted).length;

    // Habits stats - completed today
    final int completedHabitsToday = habits
        .where((habit) => habit.completedDates.contains(todayString))
        .length;

    // Today's mood
    final Mood? todayMood = moods
            .where((mood) =>
                mood.date.year == today.year &&
                mood.date.month == today.month &&
                mood.date.day == today.day)
            .isNotEmpty
        ? moods
            .where((mood) =>
                mood.date.year == today.year &&
                mood.date.month == today.month &&
                mood.date.day == today.day)
            .first
        : null;

    return Row(
      children: [
        Expanded(
          child: _buildQuickStatCard(
            title: 'Tasks',
            value: '$completedTasks/$totalTasks',
            subtitle: 'Completed',
            icon: Icons.task_alt,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            title: 'Habits',
            value: '$completedHabitsToday/${habits.length}',
            subtitle: 'Today',
            icon: Icons.track_changes,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildQuickStatCard(
            title: 'Mood',
            value: todayMood?.moodEmoji ?? '😐',
            subtitle: todayMood != null ? 'Today' : 'No mood',
            icon: Icons.mood,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                const Icon(Icons.trending_up, color: Colors.green, size: 16),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final User? user = FirebaseAuth.instance.currentUser;
    final int hour = DateTime.now().hour;
    final String greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting!',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? 'Welcome back',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ready to make today productive?',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return const Row(
      children: [
        Expanded(
          child: QuickStatsCard(
            title: 'Tasks',
            value: '0/0',
            subtitle: 'This week',
            icon: Icons.task_alt,
            color: Colors.blue,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: QuickStatsCard(
            title: 'Habits',
            value: '0',
            subtitle: 'Active streaks',
            icon: Icons.track_changes,
            color: Colors.green,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: QuickStatsCard(
            title: 'Mood',
            value: '3.0',
            subtitle: 'Average',
            icon: Icons.mood,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildTodayOverview() {
    // Get real data for progress calculation
    final List<Task> tasks = FirebaseService.getTasks();
    final List<Habit> habits = FirebaseService.getHabits();

    // Calculate task progress
    final int totalTasks = tasks.length;
    final int completedTasks = tasks.where((task) => task.isCompleted).length;
    final double taskProgress =
        totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    // Calculate habit progress for today
    final DateTime today = DateTime.now();
    final String todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final int totalHabits = habits.length;
    final int completedHabitsToday = habits
        .where((habit) => habit.completedDates.contains(todayString))
        .length;
    final double habitProgress =
        totalHabits > 0 ? completedHabitsToday / totalHabits : 0.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Today\'s Progress',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tasks Progress
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tasks Completed',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '$completedTasks',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          Text(
                            ' / $totalTasks',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: taskProgress,
                        backgroundColor: Colors.grey[300],
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${(taskProgress * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Text(
                        'Complete',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Habits Progress
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Habits Completed Today',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '$completedHabitsToday',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            ' / $totalHabits',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: habitProgress,
                        backgroundColor: Colors.grey[300],
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.green),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${(habitProgress * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Complete',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    // Get all recent data
    final List<Task> tasks = FirebaseService.getTasks();
    final List<Habit> habits = FirebaseService.getHabits();
    final List<Mood> moods = FirebaseService.getMoods();

    // Create a list of recent activities
    List<Map<String, dynamic>> recentActivities = [];

    // Add recent tasks (last 5)
    for (final task in tasks.take(5)) {
      recentActivities.add({
        'type': 'task',
        'title': task.title,
        'subtitle': task.isCompleted ? 'Completed' : 'Added',
        'time': task.createdAt,
        'icon': task.isCompleted ? Icons.check_circle : Icons.task_alt,
        'color': task.isCompleted ? Colors.green : Colors.blue,
        'category': task.category,
      });
    }

    // Add recent habits (last 5)
    for (final habit in habits.take(5)) {
      final DateTime today = DateTime.now();
      final String todayString =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final bool completedToday = habit.completedDates.contains(todayString);

      recentActivities.add({
        'type': 'habit',
        'title': habit.title,
        'subtitle': completedToday ? 'Completed today' : 'Added',
        'time': habit.createdAt,
        'icon': completedToday ? Icons.check_circle : Icons.track_changes,
        'color': completedToday ? Colors.green : Colors.orange,
        'category': habit.category,
      });
    }

    // Add recent moods (last 3)
    for (final mood in moods.take(3)) {
      recentActivities.add({
        'type': 'mood',
        'title': 'Mood: ${mood.moodLabel}',
        'subtitle': mood.note ?? 'No note',
        'time': mood.date,
        'icon': Icons.mood,
        'color': Colors.purple,
        'emoji': mood.moodEmoji,
      });
    }

    // Sort by time (most recent first)
    recentActivities.sort(
        (a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime));

    // Take only the most recent 8 items
    recentActivities = recentActivities.take(8).toList();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: Colors.green, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Recent Activity',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (recentActivities.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[400], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No recent activity yet. Start by adding your first task or habit!',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              // Scrollable list of recent activities
              SizedBox(
                height: 300, // Fixed height to make it scrollable
                child: ListView.builder(
                  itemCount: recentActivities.length,
                  itemBuilder: (context, index) {
                    final activity = recentActivities[index];
                    final DateTime time = activity['time'] as DateTime;
                    final String timeAgo = _getTimeAgo(time);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          // Icon or emoji
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  (activity['color'] as Color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: activity['type'] == 'mood'
                                ? Text(
                                    activity['emoji'] as String,
                                    style: const TextStyle(fontSize: 20),
                                  )
                                : Icon(
                                    activity['icon'] as IconData,
                                    color: activity['color'] as Color,
                                    size: 20,
                                  ),
                          ),
                          const SizedBox(width: 12),

                          // Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activity['title'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activity['subtitle'] as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (activity['category'] != null)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (activity['color'] as Color)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      activity['category'] as String,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: activity['color'] as Color,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Time ago
                          Text(
                            timeAgo,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Helper method to calculate time ago
  String _getTimeAgo(DateTime dateTime) {
    final Duration difference = DateTime.now().difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  // Tasks Tab - WITH SEARCH FUNCTIONALITY (NO FILTERS)
  Widget _buildTasksTab() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading tasks...'),
          ],
        ),
      );
    }

    final List<Task> allTasks = FirebaseService.getTasks();

    // Apply search query only
    List<Task> filteredTasks = allTasks;

    if (_searchQuery.isNotEmpty) {
      filteredTasks = filteredTasks
          .where((task) =>
              task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              task.category.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return Column(
      children: [
        // Search Bar Only
        Container(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
        ),

        // Results Summary
        if (_searchQuery.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'Found ${filteredTasks.length} task${filteredTasks.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  child: const Text('Clear search'),
                ),
              ],
            ),
          ),

        // Tasks List
        Expanded(
          child: filteredTasks.isEmpty
              ? _buildEmptyState(
                  icon: _searchQuery.isNotEmpty
                      ? Icons.search_off
                      : Icons.task_alt,
                  title: _searchQuery.isNotEmpty
                      ? 'No tasks found'
                      : 'No tasks yet',
                  subtitle: _searchQuery.isNotEmpty
                      ? 'Try adjusting your search'
                      : 'Add your first task to get started',
                )
              : RefreshIndicator(
                  onRefresh: _loadUserData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final Task task = filteredTasks[index];
                      return TaskCard(
                        key: ValueKey(task.id),
                        task: task,
                        onToggle: () => _toggleTask(task),
                        onDelete: () => _deleteTask(task),
                        onEdit: () => _editTask(task),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // Habits Tab - WITH SEARCH FUNCTIONALITY (NO FILTERS)
  Widget _buildHabitsTab() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading habits...'),
          ],
        ),
      );
    }

    final List<Habit> allHabits = FirebaseService.getHabits();

    // Apply search query only
    List<Habit> filteredHabits = allHabits;

    if (_searchQuery.isNotEmpty) {
      filteredHabits = filteredHabits
          .where((habit) =>
              habit.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              habit.category.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return Column(
      children: [
        // Search Bar Only
        Container(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search habits...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
        ),

        // Results Summary
        if (_searchQuery.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'Found ${filteredHabits.length} habit${filteredHabits.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  child: const Text('Clear search'),
                ),
              ],
            ),
          ),

        // Habits List
        Expanded(
          child: filteredHabits.isEmpty
              ? _buildEmptyState(
                  icon: _searchQuery.isNotEmpty
                      ? Icons.search_off
                      : Icons.track_changes,
                  title: _searchQuery.isNotEmpty
                      ? 'No habits found'
                      : 'No habits yet',
                  subtitle: _searchQuery.isNotEmpty
                      ? 'Try adjusting your search'
                      : 'Create your first habit to start tracking',
                )
              : RefreshIndicator(
                  onRefresh: _loadUserData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredHabits.length,
                    itemBuilder: (context, index) {
                      final Habit habit = filteredHabits[index];
                      return HabitCard(
                        key: ValueKey(habit.id),
                        habit: habit,
                        onToggle: () => _toggleHabit(habit),
                        onDelete: () => _deleteHabit(habit),
                        onEdit: () => _editHabit(habit),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // Mood Tab
  Widget _buildMoodTab() {
    return SingleChildScrollView(
      key: const PageStorageKey<String>('mood_tab'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How are you feeling today?',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  MoodSelector(
                    selectedRating: _selectedMoodRating,
                    onRatingChanged: (rating) {
                      setState(() => _selectedMoodRating = rating);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Add a note (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    onChanged: (value) {
                      setState(() => _moodNote = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isMoodLoading ? null : _saveMood,
                      child: _isMoodLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save Mood'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Mood History',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final List<Mood> moods = FirebaseService.getMoods();

              if (moods.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No mood entries yet',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                );
              }

              final List<Mood> recentMoods = moods.take(5).toList();
              return Card(
                child: Column(
                  children: recentMoods
                      .map((mood) => ListTile(
                            key: ValueKey(mood.id),
                            leading: Text(
                              mood.moodEmoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                            title: Text(mood.moodLabel),
                            subtitle:
                                mood.note != null ? Text(mood.note!) : null,
                            trailing: Text(
                              '${mood.date.day}/${mood.date.month}',
                            ),
                          ))
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    // Only show + button on Tasks and Habits tabs, not on Dashboard or Mood
    switch (_tabController.index) {
      case 1: // Tasks
        return FloatingActionButton(
          onPressed: _showAddTaskDialog,
          child: const Icon(Icons.add),
        );
      case 2: // Habits
        return FloatingActionButton(
          onPressed: _showAddHabitDialog,
          child: const Icon(Icons.add),
        );
      default:
        return null; // No + button on Dashboard and Mood tabs
    }
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Action Methods - Call setState() to refresh UI with proper error handling
  void _toggleTask(Task task) async {
    if (_isTaskLoading) return; // Prevent multiple operations

    setState(() => _isTaskLoading = true);

    try {
      final Task updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await FirebaseService.updateTask(updatedTask);
      if (mounted) {
        setState(() => _isTaskLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTaskLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update task: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _deleteTask(Task task) async {
    if (_isTaskLoading) return;

    // Show confirmation dialog
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isTaskLoading = true);

    try {
      await FirebaseService.deleteTask(task.id!);
      if (mounted) {
        setState(() => _isTaskLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTaskLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete task: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editTask(Task task) {
    _taskController.text = task.title;
    _selectedCategory = task.category;
    _showAddTaskDialog(task: task);
  }

  void _toggleHabit(Habit habit) async {
    if (_isHabitLoading) return;

    setState(() => _isHabitLoading = true);

    try {
      final DateTime today = DateTime.now();
      final String todayString =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      await FirebaseService.toggleHabitCompletion(habit.id!, todayString);
      if (mounted) {
        setState(() => _isHabitLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isHabitLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update habit: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _deleteHabit(Habit habit) async {
    if (_isHabitLoading) return;

    // Show confirmation dialog
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "${habit.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isHabitLoading = true);

    try {
      await FirebaseService.deleteHabit(habit.id!);
      if (mounted) {
        setState(() => _isHabitLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isHabitLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete habit: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editHabit(Habit habit) {
    _habitController.text = habit.title;
    _selectedHabitCategory = habit.category;
    _showAddHabitDialog(habit: habit);
  }

  void _saveMood() async {
    if (_isMoodLoading) return;

    setState(() => _isMoodLoading = true);

    try {
      final Mood mood = Mood(
        rating: _selectedMoodRating,
        note: _moodNote.isNotEmpty ? _moodNote : null,
        date: DateTime.now(),
      );

      await FirebaseService.addMood(mood);

      if (mounted) {
        setState(() {
          _selectedMoodRating = 3;
          _moodNote = '';
          _isMoodLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mood saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isMoodLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save mood: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Dialog Methods
  void _showAddTaskDialog({Task? task}) {
    final bool isEditing = task != null;
    if (!isEditing) {
      _taskController.clear();
      _selectedCategory = 'General';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Task' : 'Add New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _taskCategories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() => _selectedCategory = value!);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (_isTaskLoading || _isHabitLoading)
                  ? null
                  : () async {
                      if (_taskController.text.trim().isNotEmpty) {
                        if (isEditing) {
                          final Task updatedTask = task.copyWith(
                            title: _taskController.text.trim(),
                            category: _selectedCategory,
                          );
                          await FirebaseService.updateTask(updatedTask);
                        } else {
                          final Task newTask = Task(
                            title: _taskController.text.trim(),
                            category: _selectedCategory,
                            createdAt: DateTime.now(),
                          );
                          await FirebaseService.addTask(newTask);
                        }
                        Navigator.pop(context);
                        setState(
                            () {}); // Refresh UI after adding/updating task
                      }
                    },
              child: (_isTaskLoading || _isHabitLoading)
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Update' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddHabitDialog({Habit? habit}) {
    final bool isEditing = habit != null;
    if (!isEditing) {
      _habitController.clear();
      _selectedHabitCategory = 'Health';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Habit' : 'Add New Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _habitController,
                decoration: const InputDecoration(
                  labelText: 'Habit title',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedHabitCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _habitCategories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() => _selectedHabitCategory = value!);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (_isTaskLoading || _isHabitLoading)
                  ? null
                  : () async {
                      if (_habitController.text.trim().isNotEmpty) {
                        if (isEditing) {
                          final Habit updatedHabit = habit.copyWith(
                            title: _habitController.text.trim(),
                            category: _selectedHabitCategory,
                          );
                          await FirebaseService.updateHabit(updatedHabit);
                        } else {
                          final Habit newHabit = Habit(
                            title: _habitController.text.trim(),
                            category: _selectedHabitCategory,
                            createdAt: DateTime.now(),
                          );
                          await FirebaseService.addHabit(newHabit);
                        }
                        Navigator.pop(context);
                        setState(
                            () {}); // Refresh UI after adding/updating habit
                      }
                    },
              child: (_isTaskLoading || _isHabitLoading)
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Update' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }
}
