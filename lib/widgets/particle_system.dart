import 'package:flutter/material.dart';
import 'dart:math' as math;

class ParticleSystem extends StatefulWidget {
  final int particleCount;
  final Color particleColor;
  final double minSize;
  final double maxSize;
  final Duration duration;

  const ParticleSystem({
    super.key,
    this.particleCount = 30,
    this.particleColor = Colors.white,
    this.minSize = 2.0,
    this.maxSize = 6.0,
    this.duration = const Duration(seconds: 5),
  });

  @override
  State<ParticleSystem> createState() => _ParticleSystemState();
}

class _ParticleSystemState extends State<ParticleSystem>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _initializeParticles();
    _controller.repeat();
  }

  void _initializeParticles() {
    final random = math.Random();
    _particles = List.generate(widget.particleCount, (index) {
      return Particle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: widget.minSize + random.nextDouble() * (widget.maxSize - widget.minSize),
        speed: 0.1 + random.nextDouble() * 0.3,
        opacity: 0.3 + random.nextDouble() * 0.4,
        phase: random.nextDouble() * 2 * math.pi,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(
            particles: _particles,
            animationValue: _controller.value,
            color: widget.particleColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;
  final double phase;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.phase,
  });
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;
  final Color color;

  ParticlePainter({
    required this.particles,
    required this.animationValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    for (final particle in particles) {
      // Calculate particle position with floating animation
      final double currentY = (particle.y + animationValue * particle.speed) % 1.0;
      final double currentX = particle.x + 
          math.sin(animationValue * 2 * math.pi + particle.phase) * 0.1;
      
      // Calculate opacity with fade effect
      final double fadeOpacity = particle.opacity * 
          (1.0 - (currentY * 0.7)); // Fade as particles move down
      
      paint.color = color.withOpacity(fadeOpacity);
      
      // Draw particle
      canvas.drawCircle(
        Offset(
          currentX * size.width,
          currentY * size.height,
        ),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}