import 'dart:math' as math;
import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/views/widgets/fishing_planner_widget.dart';
import 'package:ai_wds_ghana/app/views/widgets/hourly_wave_card.dart';
import 'package:ai_wds_ghana/app/views/widgets/tide_chart_widget.dart';
import 'package:ai_wds_ghana/app/views/widgets/visibility_stat_card.dart';
import 'package:ai_wds_ghana/app/views/widgets/wave_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FisherDashboardWidget extends GetView<HomeController> {
  const FisherDashboardWidget({super.key});

  // --- SHEET 1: HOURLY DETAIL ---
  void _showHourlyMarineDetail(BuildContext context, String time, double wave) {
    bool isRisk = wave > 2.0;
    _showMarineSheet(
      context: context,
      title: "Forecast: $time",
      icon: isRisk ? Icons.warning_amber : Icons.directions_boat,
      color: isRisk ? Colors.red : Colors.blue,
      content: Column(
        children: [
          _bigValue("${wave.toStringAsFixed(1)}m"),
          Text("Forecasted Wave Height", style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 24),
          _detailRow("Status", isRisk ? "Rough" : "Manageable", "Sea State"),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            isRisk 
            ? "Waves are dangerously high at this hour. Small canoes should avoid the open sea."
            : "Conditions are standard. Ensure you carry fuel and safety gear.",
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontSize: 16, height: 1.4),
          )
        ],
      ),
    );
  }

  // --- SHEET 2: TIDE EDUCATION ---
  void _showTideEducationSheet(BuildContext context) {
    _showMarineSheet(
      context: context,
      title: "Understanding Tides",
      icon: PhosphorIcons.waveSine(PhosphorIconsStyle.fill),
      color: Colors.blue[800]!,
      content: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      Text("High Tide", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("Best for launching heavier boats. Fish often come closer to shore.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      Text("Low Tide", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("Be careful of rocks/reefs. Good for collecting shellfish/crabs.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text("Tip: The 'Slack Tide' (the hour exactly between High and Low) often has the calmest currents for setting nets."),
        ],
      ),
    );
  }

  // --- SHEET 3: FISHING FORECAST EXPLAINER ---
  void _showDailyFishForecast(BuildContext context, Map<String, dynamic> day) {
    String rating = day['rating'];
    double score = day['score']; // Assuming you stored the raw score
    
    Color color = day['color'];
    
    _showMarineSheet(
      context: context,
      title: "Fishing Outlook: ${day['day']}",
      icon: rating == "Excellent" ? PhosphorIcons.fish(PhosphorIconsStyle.fill) : Icons.block,
      color: color,
      content: Column(
        children: [
          _bigValue(rating),
          Text("Safety & Catch Score: ${score.toInt()}/100", style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 24),
          if (rating == "Poor") 
            _bulletPoint("Why? Waves are too high (>2.0m) or winds are strong (>20kn). Fish will be deep and navigation is dangerous."),
          if (rating == "Fair")
            _bulletPoint("Conditions are okay, but use caution. Expect some chop."),
          if (rating == "Excellent")
            _bulletPoint("Perfect conditions! Low wind and calm waves. Upwelling index is likely good."),
            
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Text(
              "Always trust your eyes. If the sea looks worse than the app says, stay on shore.",
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. MAIN MARINE CARD (Clickable)
        GestureDetector(
          onTap: () => _showSafetyDetails(context),
          child: _buildMainMarineCard(),
        ),

        // 2. QUICK STATS (Clickable Wrappers inside)
        _buildQuickStats(context),

        // 3. FORECAST TABS
        Container(
          margin: const EdgeInsets.symmetric(vertical: 24),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              _buildTab("Hourly", 0),
              _buildTab("Tides", 1),
              _buildTab("Fish Cond.", 2),
            ],
          ),
        ),

        // 4. DYNAMIC CONTENT
        Obx(() => AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildMarineContent(controller.farmerTabIndex.value),
            )),

        // 5. MARINE DETAILS GRID (Clickable Wrappers inside)
        _buildMarineDetailsGrid(context),

        const SizedBox(height: 40),
      ],
    );
  }

  // ============================================================================
  // 1. MAIN CARD & SAFETY SHEET
  // ============================================================================
  Widget _buildMainMarineCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => Text(
                        controller.isRedFlag.value ? "Rough Sea" : "Calm Sea",
                        style: GoogleFonts.dmSans(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )),
                  Obx(() => Text(
                        "Wind: ${controller.marineWindSpeed.value} knots",
                        style: GoogleFonts.dmSans(
                            fontSize: 16, color: Colors.white70),
                      )),
                ],
              ),
              Icon(PhosphorIcons.waves(PhosphorIconsStyle.bold),
                  size: 64, color: Colors.white),
            ],
          ),
          const SizedBox(height: 20),
          Obx(() => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: controller.isRedFlag.value ? Colors.red : Colors.green,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                        controller.isRedFlag.value
                            ? Icons.warning
                            : Icons.check_circle,
                        color: Colors.white),
                    const SizedBox(width: 8),
                    Text(controller.safetyMessage.value,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  void _showSafetyDetails(BuildContext context) {
    bool redFlag = controller.isRedFlag.value;
    _showMarineSheet(
      context: context,
      title: "Canoe Safety Check",
      icon: redFlag ? Icons.warning_amber : Icons.verified_user,
      color: redFlag ? Colors.red : Colors.green,
      content: Column(
        children: [
          Text(
            redFlag
                ? "DANGER: The sea is rough today. Landing at the beach will be difficult and dangerous."
                : "SAFE: Conditions are good for launching and landing canoes.",
            style: GoogleFonts.dmSans(fontSize: 16, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _detailRow("Safety Flag", redFlag ? "RED" : "GREEN",
              "Official Warning Status"),
          _detailRow("Main Risk", redFlag ? "Capsizing" : "None",
              "Primary Hazard"),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(
                        "Always wear your life jacket, even on Green Flag days.",
                        style: GoogleFonts.dmSans(color: Colors.blue[900])))
              ],
            ),
          )
        ],
      ),
    );
  }

  // ============================================================================
  // 2. QUICK STATS (WAVE, WIND, VISIBILITY)
  // ============================================================================
  Widget _buildQuickStats(BuildContext context) {
    return Obx(() => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Wave
              GestureDetector(
                onTap: () => _showWaveDetails(context),
                child: WaveStatCard(
                  title: "Wave Height",
                  value: "${controller.marineWaveHeight.value}m",
                  emoji: "🌊",
                  maxLimit: 3.0,
                ),
              ),
              // Wind
              GestureDetector(
                onTap: () => _showWindDetails(context),
                child: WaveStatCard(
                  title: "Wind Speed",
                  value: "${controller.marineWindSpeed.value} kn",
                  emoji: "💨",
                  maxLimit: 40.0,
                ),
              ),
              // Visibility
              GestureDetector(
                onTap: () => _showVisDetails(context),
                child: VisibilityStatCard(
                  title: "Visibility",
                  value: controller.marineVisibility.value,
                  emoji: "👁️",
                ),
              ),
            ],
          ),
        ));
  }

  void _showWaveDetails(BuildContext context) {
    double wave = double.tryParse(controller.marineWaveHeight.value) ?? 0.0;
    String impact = "Calm waters.";
    if (wave > 2.0) impact = "High waves. Risk of taking on water.";
    else if (wave > 1.5) impact = "Choppy. Hard to maneuver.";

    _showMarineSheet(
      context: context,
      title: "Wave Analysis",
      icon: Icons.waves,
      color: Colors.blue,
      content: Column(
        children: [
          _bigValue("${wave}m"),
          Text("Significant Wave Height", style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 20),
          Text(impact,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _bulletPoint("Below 1.5m: Safe for small canoes."),
          _bulletPoint("1.5m - 2.0m: Caution required."),
          _bulletPoint("Above 2.5m: Dangerous. Stay on shore."),
        ],
      ),
    );
  }

  void _showWindDetails(BuildContext context) {
    double wind = double.tryParse(controller.marineWindSpeed.value) ?? 0.0;
    _showMarineSheet(
      context: context,
      title: "Wind Strength",
      icon: PhosphorIcons.wind(PhosphorIconsStyle.fill),
      color: Colors.blueGrey,
      content: Column(
        children: [
          _bigValue("${wind.toInt()} knots"),
          const SizedBox(height: 20),
          _bulletPoint("0-10 kn: Light breeze. Smooth sailing."),
          _bulletPoint("11-16 kn: Moderate. Whitecaps appear."),
          _bulletPoint("17-21 kn: Fresh breeze. Waves get larger."),
          _bulletPoint("22+ kn: Strong warning. Risk of capsizing."),
        ],
      ),
    );
  }

  void _showVisDetails(BuildContext context) {
    String vis = controller.marineVisibility.value;
    _showMarineSheet(
      context: context,
      title: "Visibility Check",
      icon: PhosphorIcons.eye(PhosphorIconsStyle.fill),
      color: Colors.teal,
      content: Column(
        children: [
          _bigValue(vis),
          const SizedBox(height: 20),
          Text(
            vis == "High"
                ? "You can see clearly for miles. Safe navigation."
                : "Fog or Haze detected. Keep your whistle/horn ready to signal other boats.",
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontSize: 15),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // 5. MARINE DETAILS GRID (SWELL, COMPASS, TEMP, CURRENT)
  // ============================================================================
  Widget _buildMarineDetailsGrid(BuildContext context) {
    return Obx(() => Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SEA CONDITIONS',
                style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    letterSpacing: 1),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  GestureDetector(
                    onTap: () => _showSwellDetails(context),
                    child: _buildDetailCard(
                        "Swell Period",
                        controller.marineSwellPeriod.value,
                        PhosphorIcons.timer(PhosphorIconsStyle.bold),
                        Colors.purple),
                  ),
                  GestureDetector(
                    onTap: () => _showCompassDetails(context),
                    child: _buildCompassCard(controller.marineWindDir.value,
                        "${controller.marineWindSpeed.value} kn"),
                  ),
                  GestureDetector(
                    onTap: () => _showTempDetails(context),
                    child: _buildDetailCard(
                        "Water Temp",
                        controller.marineWaterTemp.value,
                        PhosphorIcons.thermometer(PhosphorIconsStyle.bold),
                        Colors.red),
                  ),
                  GestureDetector(
                    onTap: () => _showCurrentDetails(context),
                    child: _buildDetailCard(
                        "Current",
                        controller.marineCurrentSpeed.value,
                        PhosphorIcons.waveSine(PhosphorIconsStyle.bold),
                        Colors.teal),
                  ),
                ],
              ),
            ],
          ),
        ));
  }

  // --- DETAILS SHEET LOGIC ---

  void _showSwellDetails(BuildContext context) {
    String pStr = controller.marineSwellPeriod.value.replaceAll('s', '');
    double period = double.tryParse(pStr) ?? 0.0;
    
    _showMarineSheet(
      context: context,
      title: "Wave Power (Swell)",
      icon: PhosphorIcons.timer(PhosphorIconsStyle.fill),
      color: Colors.purple,
      content: Column(
        children: [
          _bigValue("${period}s"),
          Text("Seconds between waves", style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 20),
          Text(
            "This tells you the POWER of the wave, not just the height.",
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _bulletPoint("Short (<8s): Choppy, messy waves. Uncomfortable but less power."),
          _bulletPoint("Long (>12s): Groundswell. These waves contain HUGE power and will break very hard on the beach."),
          const SizedBox(height: 16),
          if (period > 11) 
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
              child: Text("Warning: Long period detected. Beach landing will be difficult due to strong shore break.", style: TextStyle(color: Colors.red[900])),
            )
        ],
      ),
    );
  }

  void _showCompassDetails(BuildContext context) {
    double dir = controller.marineWindDir.value;
    String cardDir = _getCardinalDirection(dir);
    
    _showMarineSheet(
      context: context,
      title: "Wind Direction",
      icon: PhosphorIcons.compass(PhosphorIconsStyle.fill),
      color: Colors.orange,
      content: Column(
        children: [
          _bigValue(cardDir),
          Text("Coming from ${dir.toInt()}°", style: TextStyle(color: Colors.grey[600])),
          const SizedBox(height: 20),
          Text(
            "The direction the wind is blowing FROM.",
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _bulletPoint("South/South-West Winds: Push waves onto the Ghana coast. Landing is rougher."),
          _bulletPoint("North Winds (Harmattan): Blow off-shore. The sea looks flat near the beach but gets rough deeper out."),
        ],
      ),
    );
  }

  void _showTempDetails(BuildContext context) {
    String tStr = controller.marineWaterTemp.value.replaceAll('°C', '');
    double temp = double.tryParse(tStr) ?? 26.0;
    
    _showMarineSheet(
      context: context,
      title: "Sea Temperature",
      icon: PhosphorIcons.thermometer(PhosphorIconsStyle.fill),
      color: Colors.redAccent,
      content: Column(
        children: [
          _bigValue("$temp°C"),
          const SizedBox(height: 20),
          Text("Fish Activity Indicator", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _bulletPoint("23°C - 26°C: Ideal for Sardinella/Herring (Upwelling Season)."),
          _bulletPoint("Above 28°C: Fish may dive deeper to find cooler water."),
        ],
      ),
    );
  }

  void _showCurrentDetails(BuildContext context) {
    _showMarineSheet(
      context: context,
      title: "Ocean Current",
      icon: PhosphorIcons.waveSine(PhosphorIconsStyle.fill),
      color: Colors.teal,
      content: Column(
        children: [
          _bigValue(controller.marineCurrentSpeed.value),
          const SizedBox(height: 20),
          Text("Water Movement Speed", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _bulletPoint("Strong currents can drag your nets and increase fuel consumption."),
          _bulletPoint("Always check current direction before setting stationary nets."),
        ],
      ),
    );
  }

  // ============================================================================
  // HELPERS (UI COMPONENTS)
  // ============================================================================

  void _showMarineSheet({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget content,
  }) {
    Get.bottomSheet(
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(title,
                  style: GoogleFonts.dmSans(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              content,
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _bigValue(String txt) {
    return Text(txt,
        style: GoogleFonts.dmSans(fontSize: 48, fontWeight: FontWeight.bold));
  }

  Widget _detailRow(String label, String value, String sub) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(sub,
                  style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 12)),
            ],
          ),
          Text(value,
              style: GoogleFonts.dmSans(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[800])),
        ],
      ),
    );
  }

  Widget _bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6.0),
            child: Icon(Icons.circle, size: 6, color: Colors.grey),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: GoogleFonts.dmSans(
                      color: Colors.grey[800], height: 1.4, fontSize: 15))),
        ],
      ),
    );
  }

  // --- REUSED HELPERS FROM YOUR CODE ---
  Widget _buildBaseCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }

  Widget _buildDetailCard(
      String title, String value, IconData icon, Color color) {
    return _buildBaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.dmSans(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildCompassCard(double directionDegrees, String speed) {
    return _buildBaseCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SizedBox(
              height: 50,
              width: 50,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Align(alignment: Alignment.topCenter, child: Text("N", style: TextStyle(fontSize: 8, color: Colors.grey))),
                  const Align(alignment: Alignment.bottomCenter, child: Text("S", style: TextStyle(fontSize: 8, color: Colors.grey))),
                  const Align(alignment: Alignment.centerRight, child: Text("E", style: TextStyle(fontSize: 8, color: Colors.grey))),
                  const Align(alignment: Alignment.centerLeft, child: Text("W", style: TextStyle(fontSize: 8, color: Colors.grey))),
                  Transform.rotate(
                    angle: (directionDegrees * (math.pi / 180)),
                    child: Container(
                      height: 35,
                      width: 35,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.orange.withOpacity(0.3), width: 1.5),
                      ),
                      child: Icon(PhosphorIcons.navigationArrow(PhosphorIconsStyle.bold), color: Colors.orange, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _getCardinalDirection(directionDegrees),
            style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          Text(
            "$speed (${directionDegrees.toInt()}°)",
            style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey[600]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String text, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.setFarmerTab(index),
        child: Obx(() {
          bool isSelected = controller.farmerTabIndex.value == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF1565C0) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMarineContent(int index) {
    if (index == 0) return _buildHourlyView();
    if (index == 1) return _buildTideView();
    return _buildSeasonalView();
  }

  // --- KEEP EXISTING LIST VIEWS (HOURLY, TIDE, SEASONAL) ---
  Widget _buildHourlyView() {
    return Obx(() {
      if (controller.marineHourlyWaves.isEmpty) return const CircularProgressIndicator();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Hourly Sea State", style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[800])),
              Row(
                children: [
                  _buildLegendDot(Colors.blue, "Safe"),
                  const SizedBox(width: 8),
                  _buildLegendDot(Colors.orange, "Caution"),
                  const SizedBox(width: 8),
                  _buildLegendDot(Colors.red, "Risk"),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.marineHourlyWaves.length,
              itemBuilder: (context, index) {
                final isNow = index == 0;
                // Construct simple item for tap
                return GestureDetector(
                  onTap: () => _showHourlyMarineDetail(
                    context, 
                    controller.marineHourlyTimes[index],
                    controller.marineHourlyWaves[index]
                  ),
                  child: HourlyWaveCard(
                    time: isNow ? "Now" : controller.marineHourlyTimes[index],
                    waveHeight: controller.marineHourlyWaves[index],
                    isNow: isNow,
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildTideView() {
    return Obx(() {
      return Column(
        children: [
          // 1. CHART (Education)
          TideChartWidget(tideData: controller.marineHourlyTides.toList()),
          
          const SizedBox(height: 20),
          
          // 2. LIST (Clickable for Fishing Tips)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Column(
              children: controller.tidePeaks.map((tide) {
                return GestureDetector(
                  onTap: () => _showTideEducationSheet(Get.context!),
                  child: Column(
                    children: [
                      _buildTideRow(
                        tide['type']!, 
                        tide['time']!, 
                        tide['height']!, 
                        tide['type'] == 'High Tide' ? Colors.blue : Colors.lightBlueAccent
                      ),
                      const Divider(height: 24),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    });
  }


  Widget _buildTideRow(String label, String time, String height, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(PhosphorIcons.trendUp(PhosphorIconsStyle.bold), color: color),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(time, style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 14)),
              ],
            ),
          ],
        ),
        Text(height, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue[900])),
      ],
    );
  }

 Widget _buildSeasonalView() {
    return Obx(() {
      // We iterate through the fishing forecast manually to make them clickable
      return Column(
        children: controller.fishingForecast.map((day) {
          return GestureDetector(
            onTap: () => _showDailyFishForecast(Get.context!, day),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FishingPlannerWidget(forecast: [day]), // Reuse your widget for single items
            ),
          );
        }).toList(),
      );
    });
  }

  String _getCardinalDirection(double degrees) {
    const directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
    int index = ((degrees + 22.5) % 360) ~/ 45;
    return directions[index];
  }




}