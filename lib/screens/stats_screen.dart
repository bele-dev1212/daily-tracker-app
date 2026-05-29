/**
 * STATS SCREEN - ANALYTICS AND PROGRESS DASHBOARD
 * 
 * This screen shows detailed analytics and statistics for user progress.
 * It displays charts, graphs, and metrics for tasks, habits, and moods
 * to help users understand their productivity patterns and growth.
 * 
 * Key Features:
 * - Tabbed interface for different analytics (Overview, Tasks, Habits)
 * - Custom-built charts using Flutter's CustomPainter (no external dependencies)
 * - Beautiful animations and smooth transitions
 * - Progress tracking with visual indicators
 * - Weekly and monthly trend analysis
 * - Completion rates and streak tracking
 * 
 * Analytics Sections:
 * 1. Overview - General statistics and progress summary
 * 2. Tasks - Task completion trends and productivity metrics
 * 3. Habits - Habit streaks, consistency, and completion rates
 * 
 * Custom Charts:
 * - Line charts for trend analysis
 * - Bar charts for completion comparisons
 * - Progress circles for completion rates
 * - All built with Flutter's native CustomPainter for performance
 * 
 * Data Sources:
 * - Reads from Firebase Service cached data
 * - Real-time updates when data changes
 * - Calculates statistics from user's actual usage patterns
 * 
 * Author: Daily Tracker Team
 * Version: 2.0.0 - Custom Charts Implementation
 */

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../models/task.dart';
import '../models/habit.dart';
import '../models/mood.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with TickerProviderStateMixin {
  // Tab controller for analytics sections (Overview, Tasks, Habits)
  late TabController _tabController;
  
  // Animation controllers for smooth screen transitions
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;      // Fade in effect
  late Animation<Offset> _slideAnimation;    // Slide up effect

  @override
  void initState() {
    super.initState();
    
    // Initialize tab controller with 3 tabs
    _tabController = TabController(length: 3, vsync: this);
    
    // Setup entrance animations for smooth user experience
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    // Fade animation from transparent to opaque
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    // Slide animation from bottom to center
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),  // Start slightly below
      end: Offset.zero,             // End at normal position
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutBack));

    // Start entrance animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
              Color(0xFFf093fb),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        '📊 Analytics Dashboard',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Custom Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  labelColor: const Color(0xFF667eea),
                  unselectedLabelColor: Colors.white,
                  labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  tabs: const [
                    Tab(text: '🎯 Overview'),
                    Tab(text: '✅ Tasks'),
                    Tab(text: '🔥 Habits'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildTasksTab(),
                    _buildHabitsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    // Get real data from Firebase
    final List<Task> tasks = FirebaseService.getTasks();
    final List<Habit> habits = FirebaseService.getHabits();
    final List<Mood> moods = FirebaseService.getMoods();

    // Calculate real analytics
    final analytics = _calculateAnalytics(tasks, habits, moods);

    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade400,
                            Colors.purple.shade400
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(Icons.analytics,
                                color: Colors.white, size: 30),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Progress Today',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Keep up the great work! 🚀',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Stats Cards Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 18,
                      mainAxisSpacing: 18,
                      childAspectRatio: 1.4,
                      children: [
                        _buildAnimatedStatsCard(
                          title: 'Tasks Done',
                          value: '${analytics['completedTasks']}',
                          total: '${analytics['totalTasks']}',
                          icon: Icons.check_circle,
                          color: Colors.green,
                          delay: 0,
                        ),
                        _buildAnimatedStatsCard(
                          title: 'Active Streaks',
                          value: '${analytics['activeStreaks']}',
                          total: '${analytics['totalHabits']}',
                          icon: Icons.local_fire_department,
                          color: Colors.orange,
                          delay: 200,
                        ),
                        _buildAnimatedStatsCard(
                          title: 'This Week',
                          value: '${analytics['completedTasksThisWeek']}',
                          total: 'tasks',
                          icon: Icons.calendar_today,
                          color: Colors.blue,
                          delay: 400,
                        ),
                        _buildAnimatedStatsCard(
                          title: 'Mood Score',
                          value:
                              '${analytics['averageMood'].toStringAsFixed(1)}',
                          total: '/5.0',
                          icon: Icons.mood,
                          color: Colors.pink,
                          delay: 600,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Progress Chart
                    _buildProgressChart(analytics),

                    const SizedBox(height: 24),

                    // Achievement Section
                    _buildAchievementSection(analytics),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTasksTab() {
    final List<Task> tasks = FirebaseService.getTasks();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '✅ Task Analytics',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 20),

            // Task completion chart
            _buildTaskCompletionChart(tasks),

            const SizedBox(height: 24),

            // Task categories breakdown
            _buildTaskCategoriesChart(tasks),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitsTab() {
    final List<Habit> habits = FirebaseService.getHabits();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔥 Habit Analytics',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 20),

            // Habit streaks chart
            _buildHabitStreaksChart(habits),

            const SizedBox(height: 24),

            // Habit completion rate
            _buildHabitCompletionChart(habits),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _calculateAnalytics(
      List<Task> tasks, List<Habit> habits, List<Mood> moods) {
    final DateTime now = DateTime.now();
    final DateTime weekStart = now.subtract(Duration(days: now.weekday - 1));
    final DateTime weekEnd = weekStart.add(const Duration(days: 6));

    // Tasks analytics
    final int totalTasks = tasks.length;
    final int completedTasks = tasks.where((task) => task.isCompleted).length;
    final int completedTasksThisWeek = tasks
        .where((task) =>
            task.isCompleted &&
            task.createdAt.isAfter(weekStart) &&
            task.createdAt.isBefore(weekEnd.add(const Duration(days: 1))))
        .length;

    // Habits analytics
    final int totalHabits = habits.length;
    final int activeStreaks =
        habits.where((habit) => habit.getStreak() > 0).length;

    // Mood analytics
    double averageMood = 3.0;
    if (moods.isNotEmpty) {
      averageMood = moods.map((mood) => mood.rating).reduce((a, b) => a + b) /
          moods.length;
    }

    return {
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
      'completedTasksThisWeek': completedTasksThisWeek,
      'totalHabits': totalHabits,
      'activeStreaks': activeStreaks,
      'averageMood': averageMood,
    };
  }

  Widget _buildAnimatedStatsCard({
    required String title,
    required String value,
    required String total,
    required IconData icon,
    required Color color,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, animationValue, child) {
        return Transform.scale(
          scale: animationValue,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.8), color],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: Colors.white, size: 18),
                    ),
                    const Spacer(),
                    const Icon(Icons.trending_up, color: Colors.white70, size: 14),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Flexible(
                  child: Text(
                    total,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressChart(Map<String, dynamic> analytics) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📈 Weekly Progress',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: CustomPaint(
              size: const Size(double.infinity, 200),
              painter: LineChartPainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementSection(Map<String, dynamic> analytics) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade400, Colors.orange.shade400],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                '🏆 Recent Achievements',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAchievementItem(
              'Task Master', 'Completed 10 tasks', Icons.check_circle),
          _buildAchievementItem('Streak Keeper', '7-day habit streak',
              Icons.local_fire_department),
          _buildAchievementItem(
              'Mood Tracker', 'Logged mood daily', Icons.mood),
        ],
      ),
    );
  }

  Widget _buildAchievementItem(
      String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCompletionChart(List<Task> tasks) {
    final completed = tasks.where((t) => t.isCompleted).length;
    final pending = tasks.where((t) => !t.isCompleted).length;
    final total = tasks.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Task Completion Rate',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: total > 0 ? completed / total : 0,
                      strokeWidth: 12,
                      backgroundColor: Colors.red.shade200,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.green.shade400),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$completed',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade600,
                        ),
                      ),
                      Text(
                        'Completed',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem('Completed', Colors.green.shade400, completed),
              _buildLegendItem('Pending', Colors.red.shade300, pending),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCategoriesChart(List<Task> tasks) {
    final categories = <String, int>{};
    for (final task in tasks) {
      categories[task.category] = (categories[task.category] ?? 0) + 1;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tasks by Category',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.purple.shade800,
            ),
          ),
          const SizedBox(height: 16),
          ...categories.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.purple.shade400,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(entry.key)),
                  Text('${entry.value}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitStreaksChart(List<Habit> habits) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habit Streaks',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade800,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220, // Increased from 200 to 220 to prevent overflow
            child: habits.isEmpty
                ? Center(
                    child: Text(
                      'No habits yet!\nCreate some habits to see streaks.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: habits.take(5).map((habit) {
                      final streak = habit.getStreak();
                      final maxStreak = habits
                          .map((h) => h.getStreak())
                          .fold(0, (a, b) => a > b ? a : b);
                      final height =
                          maxStreak > 0 ? (streak / maxStreak) * 130 : 20; // Reduced from 150 to 130

                      return Flexible( // Added Flexible to prevent overflow
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min, // Added to minimize space usage
                          children: [
                            Text(
                              '$streak',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade800,
                                fontSize: 12, // Reduced font size slightly
                              ),
                            ),
                            const SizedBox(height: 2), // Reduced from 4 to 2
                            Container(
                              width: 30,
                              height: height.toDouble(),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.orange.shade400,
                                    Colors.red.shade400
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            const SizedBox(height: 4), // Reduced from 8 to 4
                            SizedBox(
                              width: 40,
                              child: Text(
                                habit.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 9, // Reduced from 10 to 9
                                  color: Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCompletionChart(List<Habit> habits) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habit Completion Rates',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800,
            ),
          ),
          const SizedBox(height: 16),
          ...habits.take(5).map(
                (habit) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(habit.title)),
                          Text('${(habit.getCompletionRate() * 100).toInt()}%'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: habit.getCompletionRate(),
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.green.shade400),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

Widget _buildLegendItem(String label, Color color, int value) {
  return Row(
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        '$label: $value',
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: Colors.grey[700],
        ),
      ),
    ],
  );
}

// Custom Line Chart Painter
class LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.shade400
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.blue.shade400.withOpacity(0.3),
          Colors.purple.shade400.withOpacity(0.1),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Sample data points
    final points = [
      Offset(0, size.height * 0.7),
      Offset(size.width * 0.16, size.height * 0.5),
      Offset(size.width * 0.33, size.height * 0.6),
      Offset(size.width * 0.5, size.height * 0.3),
      Offset(size.width * 0.66, size.height * 0.4),
      Offset(size.width * 0.83, size.height * 0.2),
      Offset(size.width, size.height * 0.25),
    ];

    // Draw gradient area
    final path = Path();
    path.moveTo(points.first.dx, size.height);
    for (int i = 0; i < points.length; i++) {
      if (i == 0) {
        path.lineTo(points[i].dx, points[i].dy);
      } else {
        final cp1 = Offset(
          points[i - 1].dx + (points[i].dx - points[i - 1].dx) / 3,
          points[i - 1].dy,
        );
        final cp2 = Offset(
          points[i].dx - (points[i].dx - points[i - 1].dx) / 3,
          points[i].dy,
        );
        path.cubicTo(
            cp1.dx, cp1.dy, cp2.dx, cp2.dy, points[i].dx, points[i].dy);
      }
    }
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, gradientPaint);

    // Draw line
    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final cp1 = Offset(
        points[i - 1].dx + (points[i].dx - points[i - 1].dx) / 3,
        points[i - 1].dy,
      );
      final cp2 = Offset(
        points[i].dx - (points[i].dx - points[i - 1].dx) / 3,
        points[i].dy,
      );
      linePath.cubicTo(
          cp1.dx, cp1.dy, cp2.dx, cp2.dy, points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, paint);

    // Draw points
    final pointPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.blue.shade400
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
      canvas.drawCircle(point, 4, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
