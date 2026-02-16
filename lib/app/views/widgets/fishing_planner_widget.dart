import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FishingPlannerWidget extends StatelessWidget {
  final List<Map<String, dynamic>> forecast;

  const FishingPlannerWidget({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) return const SizedBox();

    return Column(
      children: forecast.map((day) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(
            children: [
              // 1. Day & Wave
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    Text(day['day'], style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(day['wave'], style: GoogleFonts.dmSans(fontSize: 12, color: Colors.blue)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              
              // 2. Rating Bar
             Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // FIX: Wrap the label in Flexible to prevent overflow
                        Flexible(
                          child: Text(
                            "Fishing Condition", 
                            style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 12),
                            overflow: TextOverflow.ellipsis, // truncates to "Fishing Cond..." if tight
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8), // Small gap
                        Text(
                          day['rating'], 
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.bold, 
                            color: day['color']
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (day['score'] as num).toDouble() / 100, // Ensure double cast
                        backgroundColor: Colors.grey[100],
                        color: day['color'],
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              // 3. Icon
              const SizedBox(width: 16),
              Icon(PhosphorIcons.fishSimple(PhosphorIconsStyle.fill), color: day['color'], size: 24),
            ],
          ),
        );
      }).toList(),
    );
  }
}