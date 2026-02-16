import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Import Get for the BottomSheet
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AutoScrollingAiCard extends StatefulWidget {
  final List<Map<String, String>> advisories;
  const AutoScrollingAiCard({super.key, required this.advisories});

  @override
  State<AutoScrollingAiCard> createState() => _AutoScrollingAiCardState();
}

class _AutoScrollingAiCardState extends State<AutoScrollingAiCard> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;
  bool _isUserInteracting = false; // Stop scrolling if user is touching

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
      if (_isUserInteracting) return; // Don't scroll if user is reading/tapping

      if (_currentPage < widget.advisories.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.advisories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 100,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.advisories.length,
        onPageChanged: (int page) {
          setState(() {
            _currentPage = page;
          });
        },
        itemBuilder: (context, index) {
          final item = widget.advisories[index];
          return GestureDetector(
            // Pause scrolling on tap down, resume on up
            onPanDown: (_) => _isUserInteracting = true,
            onPanCancel: () => _isUserInteracting = false,
            onPanEnd: (_) => _isUserInteracting = false,
            // Open Sheet
            onTap: () => _showAdvisoryDetail(context, item),
            child: _buildSingleCard(item),
          );
        },
      ),
    );
  }

  Widget _buildSingleCard(Map<String, String> item) {
    var style = _getStyle(item['type']);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: style['cardColor'],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (style['cardColor'] as Color).withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(style['icon'], color: style['iconColor'], size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "AI INTELLIGENCE • TAP FOR DETAILS",
                  style: GoogleFonts.dmSans(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item['message']!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 14),
        ],
      ),
    );
  }

  // --- THE NEW BOTTOM SHEET ---
  void _showAdvisoryDetail(BuildContext context, Map<String, String> item) {
    var style = _getStyle(item['type']);
    String fullMessage = item['message']!;
    
    // Split "Title: Message" into two parts for better UI
    String title = "Advisory Alert";
    String body = fullMessage;
    
    if (fullMessage.contains(":")) {
      List<String> parts = fullMessage.split(":");
      title = parts[0].trim();
      body = parts.sublist(1).join(":").trim(); // Rejoin rest in case of multiple colons
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),

              // Big Icon with Pulse Effect
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: (style['cardColor'] as Color).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(style['icon'], size: 40, color: style['cardColor']),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              
              // Priority Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: style['cardColor'],
                  borderRadius: BorderRadius.circular(20)
                ),
                child: Text(
                  "${item['type']?.toUpperCase()} PRIORITY",
                  style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              // Body Text
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200)
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text("Analysis", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      body,
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Button (Mock)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: style['cardColor'],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: Text(
                    "Understood",
                    style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // --- STYLE HELPER ---
  Map<String, dynamic> _getStyle(String? type) {
    switch (type) {
      case 'danger':
        return {
          'cardColor': const Color(0xFFB71C1C), // Red 900
          'iconColor': Colors.white,
          'icon': PhosphorIcons.warning(PhosphorIconsStyle.fill),
        };
      case 'success':
        return {
          'cardColor': const Color(0xFF1B5E20), // Green 900
          'iconColor': Colors.lightGreenAccent,
          'icon': PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
        };
      case 'warning':
        return {
          'cardColor': const Color(0xFFE65100), // Orange 900
          'iconColor': Colors.yellowAccent,
          'icon': PhosphorIcons.sun(PhosphorIconsStyle.fill),
        };
      default: // info
        return {
          'cardColor': const Color(0xFF0D47A1), // Blue 900
          'iconColor': Colors.cyanAccent,
          'icon': PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
        };
    }
  }
}