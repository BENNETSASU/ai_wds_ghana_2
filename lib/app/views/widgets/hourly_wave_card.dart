import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class HourlyWaveCard extends StatefulWidget {
  final String time;
  final double waveHeight; // Actual value (e.g. 1.8)
  final bool isNow;

  const HourlyWaveCard({
    super.key,
    required this.time,
    required this.waveHeight,
    this.isNow = false,
  });

  @override
  State<HourlyWaveCard> createState() => _HourlyWaveCardState();
}

class _HourlyWaveCardState extends State<HourlyWaveCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  // Safety Thresholds
  final double maxSafeLimit = 3.0; // 3 meters is considered very dangerous

  @override
  void initState() {
    super.initState();
    // Randomize start time slightly so waves don't look robotic (identical)
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000 + math.Random().nextInt(1000)),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getSeverityColor(double height) {
    if (height >= 2.5) return Colors.red;        // Danger
    if (height >= 1.8) return Colors.orange;     // Caution
    return const Color(0xFF1565C0);              // Safe (Blue)
  }

  @override
  Widget build(BuildContext context) {
    // Calculate how "full" the pill is
    final double percentage = (widget.waveHeight / maxSafeLimit).clamp(0.2, 1.0);
    final Color severityColor = _getSeverityColor(widget.waveHeight);

    return Container(
      width: 70,
      margin: const EdgeInsets.only(right: 12),
      clipBehavior: Clip.antiAlias, // Important: Clips wave to border radius
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: widget.isNow ? severityColor : Colors.grey.shade200,
          width: widget.isNow ? 2 : 1,
        ),
        boxShadow: widget.isNow 
          ? [BoxShadow(color: severityColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] 
          : null,
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 1. WAVE BACKGROUND
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size(70, 140), // Fill the card
                painter: _HourlyWavePainter(
                  animationValue: _controller.value,
                  percentage: percentage,
                  color: severityColor.withOpacity(0.2), // Light background fill
                ),
              );
            },
          ),

          // 2. FOREGROUND CONTENT
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // TIME
                Text(
                  widget.time,
                  style: GoogleFonts.dmSans(
                    fontSize: 12, 
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),

                // ICON (Changes color based on severity)
                Icon(
                  PhosphorIcons.waves(PhosphorIconsStyle.bold), 
                  color: severityColor, 
                  size: 28
                ),

                // DATA
                Column(
                  children: [
                    Text(
                      "${widget.waveHeight.toStringAsFixed(1)}m",
                      style: GoogleFonts.dmSans(
                        fontSize: 14, 
                        fontWeight: FontWeight.bold, 
                        color: Colors.black87
                      ),
                    ),
                    Text(
                      _getSafetyLabel(widget.waveHeight),
                      style: GoogleFonts.dmSans(
                        fontSize: 10, 
                        color: severityColor,
                        fontWeight: FontWeight.w600
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getSafetyLabel(double height) {
    if (height >= 2.5) return "Risk";
    if (height >= 1.8) return "Choppy";
    return "Calm";
  }
}

// Reuse the painter logic, tweaked for vertical filling
class _HourlyWavePainter extends CustomPainter {
  final double animationValue;
  final double percentage;
  final Color color;

  _HourlyWavePainter({required this.animationValue, required this.percentage, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final Path path = Path();

    // Height calculation: Higher percentage = Higher water level
    // In Flutter Canvas, Y=0 is top. So we subtract height * percent from total height.
    final double waveLevel = size.height - (size.height * percentage);

    path.moveTo(0, waveLevel);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        waveLevel + math.sin((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * 3,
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