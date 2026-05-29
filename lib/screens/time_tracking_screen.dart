import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../services/firebase_service.dart';
import '../models/time_entry.dart';
import '../widgets/loading_overlay.dart';

class TimeTrackingScreen extends StatefulWidget {
  const TimeTrackingScreen({super.key});

  @override
  State<TimeTrackingScreen> createState() => _TimeTrackingScreenState();
}

class _TimeTrackingScreenState extends State<TimeTrackingScreen> {
  Timer? _timer;
  TimeEntry? _activeEntry;
  bool _isLoading = false;
  String _selectedTaskId = '';
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _descriptionController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_activeEntry != null && mounted) {
        setState(() {}); // Update UI every second for running timer
      }
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseService.loadUserData();
      final timeEntries = FirebaseService.getTimeEntries();
      _activeEntry = timeEntries.where((entry) => entry.isRunning).firstOrNull;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Processing time entry...',
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Time Tracking',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
            ),
          ],
        ),
        body: Column(
          children: [
            // Active Timer Section
            _buildActiveTimerSection(),

            // Time Entries List
            Expanded(
              child: _buildTimeEntriesList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTimerSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _activeEntry != null
              ? [Colors.green.shade400, Colors.green.shade600]
              : [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (_activeEntry != null ? Colors.green : Colors.blue)
                .withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                _activeEntry != null ? Icons.timer : Icons.timer_off,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                _activeEntry != null ? 'Timer Running' : 'No Active Timer',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Timer Display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              _activeEntry?.formattedDuration ?? '00:00:00',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Task Selection and Controls
          if (_activeEntry == null) ...[
            _buildTaskSelector(),
            const SizedBox(height: 16),
            _buildStartButton(),
          ] else ...[
            _buildActiveTaskInfo(),
            const SizedBox(height: 16),
            _buildStopButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskSelector() {
    final tasks =
        FirebaseService.getTasks().where((task) => !task.isCompleted).toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedTaskId.isEmpty ? null : _selectedTaskId,
          hint: const Text(
            'Select a task to track',
            style: TextStyle(color: Colors.white70),
          ),
          dropdownColor: Colors.blue.shade700,
          style: const TextStyle(color: Colors.white),
          items: [
            const DropdownMenuItem<String>(
              value: '',
              child: Text('General Time Tracking',
                  style: TextStyle(color: Colors.white)),
            ),
            ...tasks.map((task) => DropdownMenuItem<String>(
                  value: task.id!,
                  child: Text(task.title,
                      style: const TextStyle(color: Colors.white)),
                )),
          ],
          onChanged: (value) {
            setState(() => _selectedTaskId = value ?? '');
          },
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _startTimeTracking,
        icon: const Icon(Icons.play_arrow, color: Colors.green),
        label: Text(
          'Start Timer',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.green,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTaskInfo() {
    final task = _selectedTaskId.isNotEmpty
        ? FirebaseService.getTasks()
            .where((t) => t.id == _activeEntry?.taskId)
            .firstOrNull
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.task_alt, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task?.title ?? 'General Time Tracking',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _stopTimeTracking,
        icon: const Icon(Icons.stop, color: Colors.red),
        label: Text(
          'Stop Timer',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeEntriesList() {
    final timeEntries = FirebaseService.getTimeEntries()
        .where((entry) => !entry.isRunning)
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).primaryColor.withOpacity(0.2),
              ),
            ),
          ),
          child: Text(
            'Time Entries History',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
        Expanded(
          child: timeEntries.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: timeEntries.length,
                    itemBuilder: (context, index) {
                      final entry = timeEntries[index];
                      return _buildTimeEntryCard(entry);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No time entries yet',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking time to see your entries here',
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeEntryCard(TimeEntry entry) {
    final task = entry.taskId.isNotEmpty
        ? FirebaseService.getTasks()
            .where((t) => t.id == entry.taskId)
            .firstOrNull
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.timer,
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task?.title ?? 'General Time Tracking',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (task?.category != null)
                        Text(
                          task!.category,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    entry.formattedDuration,
                    style: GoogleFonts.poppins(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${_formatTime(entry.startTime)} - ${entry.endTime != null ? _formatTime(entry.endTime!) : 'Running'}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(entry.startTime),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (entry.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                entry.description,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _startTimeTracking() async {
    setState(() => _isLoading = true);

    try {
      final newEntry = TimeEntry(
        taskId: _selectedTaskId,
        startTime: DateTime.now(),
        description: _descriptionController.text.trim(),
      );

      await FirebaseService.addTimeEntry(newEntry);
      await _loadData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Timer started successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error starting timer: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _stopTimeTracking() async {
    if (_activeEntry == null) return;

    setState(() => _isLoading = true);

    try {
      final updatedEntry = _activeEntry!.copyWith(
        endTime: DateTime.now(),
        isRunning: false,
      );

      await FirebaseService.updateTimeEntry(updatedEntry);
      await _loadData();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Timer stopped! Duration: ${updatedEntry.formattedDuration}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error stopping timer: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
