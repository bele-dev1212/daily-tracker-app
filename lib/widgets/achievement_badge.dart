import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AchievementBadge extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;
  final VoidCallback? onTap;

  const AchievementBadge({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isUnlocked,
    this.onTap,
  });

  @override
  State<AchievementBadge> createState() => _AchievementBadgeState();
}

class _AchievementBadgeState extends State<AchievementBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isUnlocked) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            // Apply scale animation only if unlocked, otherwise slightly smaller
            scale: widget.isUnlocked ? _scaleAnimation.value : 0.9,
            child: Transform.rotate(
              // Apply rotation animation only if unlocked
              angle: widget.isUnlocked ? _rotationAnimation.value : 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  // Dynamic background color based on unlock status
                  color: widget.isUnlocked 
                      ? widget.color.withOpacity(0.1)  // Colorful background when unlocked
                      : Colors.grey.withOpacity(0.1),  // Gray background when locked
                  borderRadius: BorderRadius.circular(16),
                  
                  // Dynamic border color
                  border: Border.all(
                    color: widget.isUnlocked 
                        ? widget.color      // Colorful border when unlocked
                        : Colors.grey,      // Gray border when locked
                    width: 2,
                  ),
                  
                  // Glow effect only for unlocked achievements
                  boxShadow: widget.isUnlocked ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ] : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Achievement icon in circular container
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: widget.isUnlocked 
                            ? widget.color      // Colorful icon background when unlocked
                            : Colors.grey,      // Gray icon background when locked
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.icon,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Achievement title
                    Text(
                      widget.title,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: widget.isUnlocked 
                            ? widget.color      // Colorful text when unlocked
                            : Colors.grey,      // Gray text when locked
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    
                    // Achievement description
                    Flexible(
                      child: Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.isUnlocked 
                              ? Colors.grey[700]    // Darker text when unlocked
                              : Colors.grey[500],   // Lighter text when locked
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    // "LOCKED" badge for locked achievements
                    if (!widget.isUnlocked) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'LOCKED',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}