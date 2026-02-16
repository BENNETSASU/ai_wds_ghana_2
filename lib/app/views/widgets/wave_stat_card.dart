import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WaveStatCard extends StatefulWidget {
  final String title;
  final String value; // e.g. "2.5m" or "25 kn"
  final String emoji;
  final double maxLimit; // The value at which the card is "full" (Danger)

  const WaveStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.emoji,
    required this.maxLimit,
  });

  @override
  State<WaveStatCard> createState() => _WaveStatCardState();
}

class _WaveStatCardState extends State<WaveStatCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Controls the speed of the wave ripple
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --- 1. PARSING LOGIC ---
  double _getPercentage() {
    // Extract numbers from string (e.g. "2.5m" -> 2.5)
    final numericString = widget.value.replaceAll(RegExp(r'[^0-9.]'), '');
    final double val = double.tryParse(numericString) ?? 0.0;
    
    // Calculate percentage (clamped between 0.0 and 1.0)
    return (val / widget.maxLimit).clamp(0.0, 1.0);
  }

  // --- 2. COLOR LOGIC ---
  Color _getSeverityColor(double percent) {
    if (percent > 0.75) return Colors.redAccent; // Danger
    if (percent > 0.45) return Colors.orangeAccent; // Caution
    return Colors.green; // Safe
  }

  @override
  Widget build(BuildContext context) {
    final percentage = _getPercentage();
    final waveColor = _getSeverityColor(percentage);

    return Column(
      children: [
        Container(
          height: 100, // Fixed height for the square card
          width: 100,
          clipBehavior: Clip.antiAlias, // Clips the wave inside the rounded corners
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // A. THE WAVE BACKGROUND
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _WavePainter(
                      animationValue: _controller.value,
                      percentage: percentage,
                      color: waveColor.withOpacity(0.3), // Lighter fill
                    ),
                    child: Container(),
                  );
                },
              ),

              // B. THE CONTENT (Text & Emoji)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.emoji, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 4),
                  Text(
                    widget.value,
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.title,
          style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }
}

// --- 3. CUSTOM PAINTER (THE MATH) ---
class _WavePainter extends CustomPainter {
  final double animationValue;
  final double percentage;
  final Color color;

  _WavePainter({
    required this.animationValue,
    required this.percentage,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final Path path = Path();

    // Map percentage to height (0.0 = bottom, 1.0 = top)
    // We invert it because Y=0 is the top in Flutter
    final double waveHeight = size.height * (1 - percentage);

    // Draw the sine wave
    path.moveTo(0, waveHeight);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        waveHeight +
            math.sin((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * 4,
            // The '* 4' controls the wave amplitude (height of ripples)
      );
    }

    // Close the shape to fill the bottom
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}