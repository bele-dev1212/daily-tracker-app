import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../models/mood.dart';
import '../screens/achievements_screen.dart';
import '../screens/goals_screen.dart';
import '../screens/time_tracking_screen.dart';

class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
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
                Icon(Icons.flash_on, color: Colors.amber, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Quick Actions',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    context,
                    icon: Icons.emoji_events,
                    label: 'Achievements',
                    subtitle: _getAchievementStatus(),
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AchievementsScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionButton(
                    context,
                    icon: Icons.flag,
                    label: 'Goals',
                    subtitle: _getGoalsStatus(),
                    color: Colors.green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const GoalsScreen()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    context,
                    icon: Icons.timer,
                    label: 'Time Track',
                    subtitle: _getTimeTrackingStatus(),
                    color: Colors.orange,
                    onTap: () => _showQuickTimer(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionButton(
                    context,
                    icon: Icons.mood,
                    label: 'Quick Mood',
                    subtitle: _getMoodStatus(),
                    color: Colors.pink,
                    onTap: () => _showQuickMood(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getGoalsStatus() {
    final goals = FirebaseService.getGoals();
    final completedGoals = goals.where((goal) => goal.isCompleted).length;
    return '$completedGoals/${goals.length} done';
  }

  String _getTimeTrackingStatus() {
    final timeEntries = FirebaseService.getTimeEntries();
    final activeEntry =
        timeEntries.where((entry) => entry.isRunning).firstOrNull;

    if (activeEntry != null) {
      return 'Running';
    }

    final today = DateTime.now();
    final todayEntries = timeEntries
        .where((entry) =>
            entry.startTime.year == today.year &&
            entry.startTime.month == today.month &&
            entry.startTime.day == today.day)
        .toList();

    if (todayEntries.isNotEmpty) {
      final totalMinutes =
          todayEntries.fold(0, (sum, entry) => sum + entry.duration.inMinutes);
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      return '${hours}h ${minutes}m today';
    }

    return 'Start timer';
  }

  String _getMoodStatus() {
    final moods = FirebaseService.getMoods();
    final today = DateTime.now();

    final todayMood = moods
        .where((mood) =>
            mood.date.year == today.year &&
            mood.date.month == today.month &&
            mood.date.day == today.day)
        .firstOrNull;

    if (todayMood != null) {
      return '${todayMood.moodEmoji} Today';
    }

    return 'Log mood';
  }

  String _getAchievementStatus() {
    // Simple achievement count - in a real app you'd calculate this properly
    final habits = FirebaseService.getHabits();
    final tasks = FirebaseService.getTasks();
    final moods = FirebaseService.getMoods();

    int unlockedCount = 0;

    // Basic achievements
    if (habits.isNotEmpty) unlockedCount++;
    if (tasks.any((t) => t.isCompleted)) unlockedCount++;
    if (moods.isNotEmpty) unlockedCount++;
    if (habits.any((h) => h.getStreak() >= 7)) unlockedCount++;

    return '$unlockedCount unlocked';
  }

  void _showQuickTimer(BuildContext context) {
    // Navigate to time tracking screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TimeTrackingScreen()),
    );
  }

  void _showQuickMood(BuildContext context) {
    // Show quick mood dialog
    showDialog(
      context: context,
      builder: (context) => _QuickMoodDialog(),
    );
  }
}

class _QuickMoodDialog extends StatefulWidget {
  @override
  State<_QuickMoodDialog> createState() => _QuickMoodDialogState();
}

class _QuickMoodDialogState extends State<_QuickMoodDialog> {
  int _selectedRating = 3;
  final TextEditingController _noteController = TextEditingController();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _moodOptions = [
    {'rating': 1, 'emoji': '😢', 'label': 'Very Bad'},
    {'rating': 2, 'emoji': '😞', 'label': 'Bad'},
    {'rating': 3, 'emoji': '😐', 'label': 'Okay'},
    {'rating': 4, 'emoji': '😊', 'label': 'Good'},
    {'rating': 5, 'emoji': '😄', 'label': 'Great'},
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.mood, color: Colors.pink),
          const SizedBox(width: 8),
          Text(
            'Quick Mood Log',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How are you feeling right now?',
                style: GoogleFonts.poppins(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Mood selector - Scrollable to prevent overflow
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _moodOptions.map((mood) {
                    final isSelected = _selectedRating == mood['rating'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedRating = mood['rating']),
                        child: Container(
                          width: 60,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.pink.withOpacity(0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.pink
                                  : Colors.grey.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                mood['emoji'],
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mood['label'],
                                style: TextStyle(
                                  fontSize: 9,
                                  color: isSelected
                                      ? Colors.pink
                                      : Colors.grey[600],
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),

              // Optional note
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Add a note (optional)',
                  hintText: 'What made you feel this way?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.note),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                maxLines: 2,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveMood,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Save Mood'),
        ),
      ],
    );
  }

  void _saveMood() async {
    setState(() => _isLoading = true);

    try {
      final mood = Mood(
        rating: _selectedRating,
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
        date: DateTime.now(),
      );

      await FirebaseService.addMood(mood);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(_moodOptions[_selectedRating - 1]['emoji']),
                const SizedBox(width: 8),
                const Text('Mood saved successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving mood: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
