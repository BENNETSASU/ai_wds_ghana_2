import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VisibilityStatCard extends StatefulWidget {
  final String title;
  final String value; // e.g. "Low", "High", "12km"
  final String emoji;

  const VisibilityStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.emoji,
  });

  @override
  State<VisibilityStatCard> createState() => _VisibilityStatCardState();
}

class _VisibilityStatCardState extends State<VisibilityStatCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // Slower, "fog-like" movement
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --- 1. SEVERITY LOGIC (Inverted) ---
  // Returns a fill percentage (0.0 to 1.0) representing "Fog Density"
  double _getFillPercentage() {
    String val = widget.value.toLowerCase();
    
    // Text-based logic
    if (val.contains("low")) return 0.9;    // High Density Fog
    if (val.contains("medium")) return 0.5; // Medium Fog
    if (val.contains("high")) return 0.1;   // Clear Sky (Low fill)

    // Numeric fallback (e.g., "2km")
    // Let's assume < 2km is bad, > 10km is good
    final numericString = widget.value.replaceAll(RegExp(r'[^0-9.]'), '');
    final double distance = double.tryParse(numericString) ?? 10.0;
    
    if (distance < 2) return 0.9;
    if (distance < 10) return 0.5;
    return 0.1;
  }

  // --- 2. COLOR LOGIC ---
  Color _getSeverityColor(double fillPercent) {
    // High fill (Low Vis) = Red
    if (fillPercent > 0.8) return Colors.redAccent;
    // Medium fill = Yellow/Orange
    if (fillPercent > 0.4) return Colors.orangeAccent;
    // Low fill (High Vis) = Green
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final fillPercent = _getFillPercentage();
    final waveColor = _getSeverityColor(fillPercent);

    return Column(
      children: [
        Container(
          height: 100,
          width: 100,
          clipBehavior: Clip.antiAlias,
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
              // A. THE FOG/WAVE BACKGROUND
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _FogPainter(
                      animationValue: _controller.value,
                      percentage: fillPercent,
                      color: waveColor.withOpacity(0.3),
                    ),
                    child: Container(),
                  );
                },
              ),

              // B. THE CONTENT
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

// Reusing the painter logic but simpler naming
class _FogPainter extends CustomPainter {
  final double animationValue;
  final double percentage;
  final Color color;

  _FogPainter({
    required this.animationValue,
    required this.percentage,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final Path path = Path();

    // Invert height so logic matches: 0.9 fill = High on screen
    final double waterLevel = size.height * (1 - percentage);

    path.moveTo(0, waterLevel);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        waterLevel + math.sin((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * 3,
      );
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}