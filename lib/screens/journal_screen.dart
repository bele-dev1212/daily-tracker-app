import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../models/journal_entry.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagController = TextEditingController();

  List<String> _tags = [];
  String? _selectedMood;

  final List<String> _moodOptions = [
    '😄 Happy',
    '😊 Content',
    '😐 Neutral',
    '😕 Sad',
    '😢 Very Sad',
    '😤 Frustrated',
    '😴 Tired',
    '🤔 Thoughtful',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Journal',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddEntryDialog,
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final List<JournalEntry> entries = FirebaseService.getJournalEntries();
          
          if (entries.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _buildJournalCard(entry);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.book_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No journal entries yet',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start writing your thoughts and experiences',
            style: TextStyle(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddEntryDialog,
            icon: const Icon(Icons.add),
            label: const Text('Write First Entry'),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalCard(JournalEntry entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showEntryDetails(entry),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.title,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (entry.isFavorite)
                    const Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 20,
                    ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'favorite',
                        child: Row(
                          children: [
                            Icon(entry.isFavorite
                                ? Icons.favorite_border
                                : Icons.favorite),
                            const SizedBox(width: 8),
                            Text(entry.isFavorite
                                ? 'Remove from favorites'
                                : 'Add to favorites'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Edit')
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) =>
                        _handleEntryAction(value.toString(), entry),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.content,
                style: TextStyle(
                  color: Colors.grey[700],
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (entry.mood != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        entry.mood!,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    '${entry.createdAt.day}/${entry.createdAt.month}/${entry.createdAt.year}',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (entry.tags.isNotEmpty)
                    Text(
                      '${entry.tags.length} tag${entry.tags.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEntryDialog({JournalEntry? entry}) {
    final isEditing = entry != null;

    if (isEditing) {
      _titleController.text = entry.title;
      _contentController.text = entry.content;
      _tags = List.from(entry.tags);
      _selectedMood = entry.mood;
    } else {
      _titleController.clear();
      _contentController.clear();
      _tags.clear();
      _selectedMood = null;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Entry' : 'New Journal Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedMood,
                  decoration: const InputDecoration(
                    labelText: 'Mood (optional)',
                    border: OutlineInputBorder(),
                  ),
                  items: _moodOptions.map((mood) {
                    return DropdownMenuItem(
                      value: mood,
                      child: Text(mood),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => _selectedMood = value);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tagController,
                        decoration: const InputDecoration(
                          labelText: 'Add tag',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (_tagController.text.trim().isNotEmpty) {
                          setDialogState(() {
                            _tags.add(_tagController.text.trim());
                            _tagController.clear();
                          });
                        }
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
                if (_tags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _tags
                        .map((tag) => Chip(
                              label: Text(tag),
                              onDeleted: () {
                                setDialogState(() => _tags.remove(tag));
                              },
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_titleController.text.trim().isNotEmpty &&
                    _contentController.text.trim().isNotEmpty) {
                  if (isEditing) {
                    final updatedEntry = entry.copyWith(
                      title: _titleController.text.trim(),
                      content: _contentController.text.trim(),
                      mood: _selectedMood,
                      tags: _tags,
                      updatedAt: DateTime.now(),
                    );
                    await FirebaseService.updateJournalEntry(updatedEntry);
                  } else {
                    final newEntry = JournalEntry(
                      title: _titleController.text.trim(),
                      content: _contentController.text.trim(),
                      createdAt: DateTime.now(),
                      mood: _selectedMood,
                      tags: _tags,
                    );
                    await FirebaseService.addJournalEntry(newEntry);
                  }
                  Navigator.pop(context);
                  setState(() {}); // Refresh UI after adding/updating journal entry
                }
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEntryDetails(JournalEntry entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(entry.content),
              if (entry.mood != null) ...[
                const SizedBox(height: 16),
                Text('Mood: ${entry.mood}'),
              ],
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Tags: ${entry.tags.join(', ')}'),
              ],
              const SizedBox(height: 16),
              Text(
                'Created: ${entry.createdAt.day}/${entry.createdAt.month}/${entry.createdAt.year}',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddEntryDialog(entry: entry);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _handleEntryAction(String action, JournalEntry entry) async {
    switch (action) {
      case 'favorite':
        final updatedEntry = entry.copyWith(isFavorite: !entry.isFavorite);
        await FirebaseService.updateJournalEntry(updatedEntry);
        setState(() {}); // Refresh UI after updating favorite
        break;
      case 'edit':
        _showAddEntryDialog(entry: entry);
        break;
      case 'delete':
        await FirebaseService.deleteJournalEntry(entry.id!);
        setState(() {}); // Refresh UI after deleting entry
        break;
    }
  }
}
