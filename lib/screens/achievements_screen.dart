import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../widgets/achievement_badge.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Achievements',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProgressCard(),
            const SizedBox(height: 24),
            _buildAchievementSection(
                'Habit Achievements', _getHabitAchievements()),
            const SizedBox(height: 24),
            _buildAchievementSection(
                'Task Achievements', _getTaskAchievements()),
            const SizedBox(height: 24),
            _buildAchievementSection(
                'Mood Achievements', _getMoodAchievements()),
            const SizedBox(height: 24),
            _buildAchievementSection(
                'Special Achievements', _getSpecialAchievements()),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    final achievements = [
      ..._getHabitAchievements(),
      ..._getTaskAchievements(),
      ..._getMoodAchievements(),
      ..._getSpecialAchievements(),
    ];

    final unlockedCount =
        achievements.where((a) => a['isUnlocked'] == true).length;
    final totalCount = achievements.length;
    final progress = totalCount > 0 ? unlockedCount / totalCount : 0.0;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade400,
              Colors.purple.shade600,
              Colors.indigo.shade500,
            ],
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Achievement Progress',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$unlockedCount of $totalCount unlocked',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementSection(
      String title, List<Map<String, dynamic>> achievements) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) {
            final achievement = achievements[index];
            return AchievementBadge(
              title: achievement['title'],
              description: achievement['description'],
              icon: achievement['icon'],
              color: achievement['color'],
              isUnlocked: achievement['isUnlocked'],
              onTap: () => _showAchievementDetails(achievement),
            );
          },
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getHabitAchievements() {
    final habits = FirebaseService.getHabits();

    return [
      {
        'title': 'First Step',
        'description': 'Create your first habit',
        'icon': Icons.flag,
        'color': Colors.green,
        'isUnlocked': habits.isNotEmpty,
      },
      {
        'title': 'Week Warrior',
        'description': 'Complete a habit for 7 days straight',
        'icon': Icons.local_fire_department,
        'color': Colors.orange,
        'isUnlocked': habits.any((h) => h.getStreak() >= 7),
      },
      {
        'title': 'Habit Master',
        'description': 'Maintain a 30-day streak',
        'icon': Icons.star,
        'color': Colors.purple,
        'isUnlocked': habits.any((h) => h.getStreak() >= 30),
      },
      {
        'title': 'Consistency King',
        'description': 'Have 5 active habits',
        'icon': Icons.workspace_premium,
        'color': Colors.amber,
        'isUnlocked': habits.length >= 5,
      },
    ];
  }

  List<Map<String, dynamic>> _getTaskAchievements() {
    final tasks = FirebaseService.getTasks();
    final completedTasks = tasks.where((t) => t.isCompleted).length;

    return [
      {
        'title': 'Getting Started',
        'description': 'Complete your first task',
        'icon': Icons.check_circle,
        'color': Colors.blue,
        'isUnlocked': completedTasks > 0,
      },
      {
        'title': 'Productive Day',
        'description': 'Complete 5 tasks in one day',
        'icon': Icons.trending_up,
        'color': Colors.green,
        'isUnlocked': _checkDailyTaskCompletion(5),
      },
      {
        'title': 'Task Crusher',
        'description': 'Complete 50 tasks total',
        'icon': Icons.bolt,
        'color': Colors.red,
        'isUnlocked': completedTasks >= 50,
      },
      {
        'title': 'Perfectionist',
        'description': 'Complete 100 tasks total',
        'icon': Icons.diamond,
        'color': Colors.indigo,
        'isUnlocked': completedTasks >= 100,
      },
    ];
  }

  List<Map<String, dynamic>> _getMoodAchievements() {
    final moods = FirebaseService.getMoods();

    return [
      {
        'title': 'Mood Tracker',
        'description': 'Log your first mood',
        'icon': Icons.mood,
        'color': Colors.pink,
        'isUnlocked': moods.isNotEmpty,
      },
      {
        'title': 'Emotional Awareness',
        'description': 'Log mood for 7 consecutive days',
        'icon': Icons.psychology,
        'color': Colors.teal,
        'isUnlocked': _checkConsecutiveMoodDays(7),
      },
      {
        'title': 'Happiness Seeker',
        'description': 'Log 10 happy moods (4-5 rating)',
        'icon': Icons.sentiment_very_satisfied,
        'color': Colors.yellow,
        'isUnlocked': moods.where((m) => m.rating >= 4).length >= 10,
      },
      {
        'title': 'Mindful Month',
        'description': 'Log mood for 30 days',
        'icon': Icons.self_improvement,
        'color': Colors.deepPurple,
        'isUnlocked': moods.length >= 30,
      },
    ];
  }

  List<Map<String, dynamic>> _getSpecialAchievements() {
    final habits = FirebaseService.getHabits();
    final tasks = FirebaseService.getTasks();
    final moods = FirebaseService.getMoods();

    return [
      {
        'title': 'Well Rounded',
        'description': 'Use all main features (tasks, habits, moods)',
        'icon': Icons.all_inclusive,
        'color': Colors.cyan,
        'isUnlocked': habits.isNotEmpty && tasks.isNotEmpty && moods.isNotEmpty,
      },
      {
        'title': 'Early Bird',
        'description': 'Complete a task before 8 AM',
        'icon': Icons.wb_sunny,
        'color': Colors.orange,
        'isUnlocked': _checkEarlyTaskCompletion(),
      },
      {
        'title': 'Night Owl',
        'description': 'Complete a task after 10 PM',
        'icon': Icons.nightlight,
        'color': Colors.indigo,
        'isUnlocked': _checkLateTaskCompletion(),
      },
      {
        'title': 'Dedication',
        'description': 'Use the app for 30 consecutive days',
        'icon': Icons.calendar_month,
        'color': Colors.green,
        'isUnlocked': _checkAppUsageStreak(30),
      },
    ];
  }

  bool _checkDailyTaskCompletion(int targetCount) {
    final tasks = FirebaseService.getTasks();
    final tasksByDay = <String, int>{};

    for (final task in tasks.where((t) => t.isCompleted)) {
      final dayKey =
          '${task.createdAt.year}-${task.createdAt.month}-${task.createdAt.day}';
      tasksByDay[dayKey] = (tasksByDay[dayKey] ?? 0) + 1;
    }

    return tasksByDay.values.any((count) => count >= targetCount);
  }

  bool _checkConsecutiveMoodDays(int targetDays) {
    final moods = FirebaseService.getMoods();
    if (moods.length < targetDays) return false;

    final sortedMoods = moods.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    int consecutiveDays = 1;
    for (int i = 1; i < sortedMoods.length; i++) {
      final currentDate = sortedMoods[i].date;
      final previousDate = sortedMoods[i - 1].date;

      if (previousDate.difference(currentDate).inDays == 1) {
        consecutiveDays++;
        if (consecutiveDays >= targetDays) return true;
      } else {
        consecutiveDays = 1;
      }
    }

    return false;
  }

  bool _checkEarlyTaskCompletion() {
    final tasks = FirebaseService.getTasks();
    return tasks.any((task) => task.isCompleted && task.createdAt.hour < 8);
  }

  bool _checkLateTaskCompletion() {
    final tasks = FirebaseService.getTasks();
    return tasks.any((task) => task.isCompleted && task.createdAt.hour >= 22);
  }

  bool _checkAppUsageStreak(int targetDays) {
    // This would require tracking daily app usage
    // For now, we'll use a simple heuristic based on data creation
    final allDates = <DateTime>[];

    allDates.addAll(FirebaseService.getTasks().map((t) => t.createdAt));
    allDates.addAll(FirebaseService.getHabits().map((h) => h.createdAt));
    allDates.addAll(FirebaseService.getMoods().map((m) => m.date));

    if (allDates.isEmpty) return false;

    allDates.sort((a, b) => b.compareTo(a));

    final uniqueDays = <String>{};
    for (final date in allDates) {
      uniqueDays.add('${date.year}-${date.month}-${date.day}');
    }

    return uniqueDays.length >= targetDays;
  }

  void _showAchievementDetails(Map<String, dynamic> achievement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: achievement['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                achievement['icon'],
                color: achievement['color'],
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                achievement['title'],
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(achievement['description']),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: achievement['isUnlocked']
                    ? Colors.green.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    achievement['isUnlocked'] ? Icons.check_circle : Icons.lock,
                    color:
                        achievement['isUnlocked'] ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      achievement['isUnlocked']
                          ? 'Achievement Unlocked!'
                          : 'Keep working to unlock this achievement',
                      style: TextStyle(
                        color: achievement['isUnlocked']
                            ? Colors.green
                            : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
