import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MoodSelector extends StatelessWidget {
  final int selectedRating;
  final Function(int) onRatingChanged;

  const MoodSelector({
    super.key,
    required this.selectedRating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (index) {
            final rating = index + 1;
            final isSelected = rating == selectedRating;
            
            return GestureDetector(
              onTap: () => onRatingChanged(rating),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 60 : 50,
                height: isSelected ? 60 : 50,
                decoration: BoxDecoration(
                  color: isSelected ? _getMoodColor(rating) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isSelected ? _getMoodColor(rating) : Colors.grey[300]!,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _getMoodEmoji(rating),
                    style: TextStyle(
                      fontSize: isSelected ? 28 : 24,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Text(
          _getMoodLabel(selectedRating),
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _getMoodColor(selectedRating),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _getMoodDescription(selectedRating),
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _getMoodEmoji(int rating) {
    switch (rating) {
      case 1:
        return '😢';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }

  String _getMoodLabel(int rating) {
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

  String _getMoodDescription(int rating) {
    switch (rating) {
      case 1:
        return 'Having a really tough day';
      case 2:
        return 'Feeling down today';
      case 3:
        return 'Just an ordinary day';
      case 4:
        return 'Feeling good and positive';
      case 5:
        return 'Amazing day, feeling fantastic!';
      default:
        return 'Just an ordinary day';
    }
  }

  Color _getMoodColor(int rating) {
    switch (rating) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.grey;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}