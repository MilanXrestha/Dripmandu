import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnimationParticles extends StatefulWidget {
  final int particleCount;
  final int starCount;
  final bool isDarkMode;
  final double particleSpeed;
  final double maxParticleSize;
  final Color? particleColor;
  final Color? starColor;

  const AnimationParticles({
    Key? key,
    this.particleCount = 50,
    this.starCount = 25,
    required this.isDarkMode,
    this.particleSpeed = 0.001,
    this.maxParticleSize = 3.0,
    this.particleColor,
    this.starColor,
  }) : super(key: key);

  @override
  State<AnimationParticles> createState() => _AnimationParticlesState();
}

class _AnimationParticlesState extends State<AnimationParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> particles = [];
  final List<Star> stars = [];

  @override
  void initState() {
    super.initState();

    // Initialize particles
    for (int i = 0; i < widget.particleCount; i++) {
      particles.add(Particle(
        speed: widget.particleSpeed,
        maxSize: widget.maxParticleSize,
      ));
    }

    // Initialize stars
    for (int i = 0; i < widget.starCount; i++) {
      stars.add(Star());
    }

    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: ParticleStarPainter(
              particles: particles,
              stars: stars,
              progress: _controller.value,
              isDarkMode: widget.isDarkMode,
              particleColor: widget.particleColor,
              starColor: widget.starColor,
            ),
          );
        },
      ),
    );
  }
}

class Particle {
  late double x;
  late double y;
  late double speed;
  late double radius;
  late double opacity;
  late double angle;
  late double rotationSpeed;

  Particle({double speed = 0.001, double maxSize = 3.0}) {
    final random = math.Random();
    x = random.nextDouble();
    y = random.nextDouble();
    this.speed = speed * (0.5 + random.nextDouble() * 1.5);
    radius = 1 + random.nextDouble() * maxSize;
    opacity = 0.2 + random.nextDouble() * 0.4;
    angle = random.nextDouble() * 2 * math.pi;
    rotationSpeed = (random.nextDouble() - 0.5) * 0.02;
  }

  void update(double progress) {
    y -= speed;
    angle += rotationSpeed;
    x += math.sin(angle) * 0.0001;

    if (y < -0.1) {
      y = 1.1;
      x = math.Random().nextDouble();
    }
    if (x < -0.1) x = 1.1;
    if (x > 1.1) x = -0.1;
  }
}

class Star {
  late double x;
  late double y;
  late double opacity;
  late double maxOpacity;
  late double twinkleSpeed;
  late double size;

  Star() {
    final random = math.Random();
    x = random.nextDouble();
    y = random.nextDouble();
    maxOpacity = 0.3 + random.nextDouble() * 0.5;
    opacity = random.nextDouble() * maxOpacity;
    twinkleSpeed = 0.01 + random.nextDouble() * 0.02;
    size = 1 + random.nextDouble() * 2;
  }

  void update(double progress) {
    opacity += twinkleSpeed * (math.Random().nextBool() ? 1 : -1);
    opacity = opacity.clamp(0.0, maxOpacity);
  }
}

class ParticleStarPainter extends CustomPainter {
  final List<Particle> particles;
  final List<Star> stars;
  final double progress;
  final bool isDarkMode;
  final Color? particleColor;
  final Color? starColor;

  ParticleStarPainter({
    required this.particles,
    required this.stars,
    required this.progress,
    required this.isDarkMode,
    this.particleColor,
    this.starColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw particles
    for (var particle in particles) {
      particle.update(progress);

      paint.color = (particleColor ??
          (isDarkMode ? Colors.white : Colors.blue.shade300))
          .withOpacity(particle.opacity);

      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.radius,
        paint,
      );
    }

    // Draw stars
    for (var star in stars) {
      star.update(progress);

      paint.color = (starColor ??
          (isDarkMode ? Colors.yellow.shade200 : Colors.blue.shade200))
          .withOpacity(star.opacity);

      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}