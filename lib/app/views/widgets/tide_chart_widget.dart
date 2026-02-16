import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TideChartWidget extends StatelessWidget {
  final List<double> tideData;

  const TideChartWidget({super.key, required this.tideData});

  @override
  Widget build(BuildContext context) {
    if (tideData.isEmpty) return const SizedBox.shrink();

    // 1. Calculate Min/Max for Scaling
    double maxTide = tideData.reduce((a, b) => a > b ? a : b);
    double minTide = tideData.reduce((a, b) => a < b ? a : b);
    double range = maxTide - minTide;
    if (range == 0) range = 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("24h Tide Cycle",
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: Text("MSL (m)",
                    style: GoogleFonts.dmSans(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue)),
              )
            ],
          ),
          const SizedBox(height: 20),

          // Chart Body
          SizedBox(
            height: 150,
            child: Row(
              children: [
                // Y-AXIS
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(maxTide.toStringAsFixed(1),
                        style: _axisStyle()),
                    Text((maxTide - (range / 2)).toStringAsFixed(1),
                        style: _axisStyle()),
                    Text(minTide.toStringAsFixed(1),
                        style: _axisStyle()),
                  ],
                ),
                const SizedBox(width: 12),

                // THE WAVE BARS
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: tideData.length,
                    itemBuilder: (context, index) {
                      double value = tideData[index];
                      // Normalize value between 0.0 and 1.0
                      double normalized = (value - minTide) / range;
                      
                      // Time Label (assuming data starts 'Now' and is hourly)
                      String timeLabel = "${DateTime.now().add(Duration(hours: index)).hour}:00";

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // The "Wave" Bar
                          Tooltip(
                            message: "Height: ${value.toStringAsFixed(2)}m\nTime: $timeLabel",
                            preferBelow: false,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.blue[900], borderRadius: BorderRadius.circular(8)),
                            textStyle: GoogleFonts.dmSans(color: Colors.white),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 100 * normalized + 10, // Minimum height 10
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(4),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.blue[700]!,
                                    Colors.blue[200]!
                                  ]
                                )
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // X-Axis Label (Show every 4th label to avoid clutter)
                          if (index % 4 == 0)
                            Text(timeLabel, style: _axisStyle())
                          else
                            const SizedBox(height: 10), // Placeholder
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _axisStyle() => GoogleFonts.dmSans(fontSize: 10, color: Colors.grey);
}