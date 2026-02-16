import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/data/model/dailyItem.dart';
import 'package:ai_wds_ghana/app/data/model/hourlyItem.dart';
import 'package:ai_wds_ghana/app/data/model/weather_detailItem.dart';
import 'package:ai_wds_ghana/app/views/widgets/bouncing_Emoji.dart';
import 'package:ai_wds_ghana/app/views/widgets/sunArc_Painter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart'; 

class PublicDashboardWidget extends GetView<HomeController> {
  const PublicDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. MAIN CARD (Flood Risk + Lottie)
        _buildMainWeatherCard(context),

// 2. LIFESTYLE ADVICE (New Section)
        _buildLifestyleSection(),


        // 3. HOURLY FORECAST (Today Section)
        _buildTodaySection(),

        // 4. DAILY FORECAST LIST (Now Interactive)
        _buildDailyForecastSection(context),


        // 5. DETAILS GRID
        _buildWeatherDetailsSection(),

        const SizedBox(height: 40),
      ],
    );
  }

  // ============================================================================
  // WIDGET IMPLEMENTATIONS
  // ============================================================================

  Widget _buildMainWeatherCard(BuildContext context) {
    return Obx(() {
      // 1. Get Logic Variables
      int rainChance = int.tryParse(controller.rainChance.value) ?? 0;
      double lastRain = controller.last24hRain.value;
      int code = controller.weatherIconCode.value;

      // 2. Flood Logic & Colors
      bool highRisk = (rainChance > 70 && lastRain > 20);
      
      // Modern Gradient Colors (Slightly adjusted for vibrancy)
      Color startColor = highRisk ? const Color(0xFFD32F2F) : const Color(0xFFFF6D00); // Red vs Deep Orange
      Color endColor = highRisk ? const Color(0xFFB71C1C) : const Color(0xFFFFAB00);   // Dark Red vs Amber
      Color shadowColor = startColor.withOpacity(0.4);

      // Text Content
      String title = highRisk ? "Flood Alert" : (rainChance > 50 ? "Rainy Day" : controller.weatherDesc.value);
      String subText = highRisk ? "Drainage overflow likely." : "Feels like ${controller.currentTempapparent.value}";

      return GestureDetector(
        onTap: () => _showDetailedDailyReport(context),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24), // More rounded corners
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [startColor, endColor],
            ),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 24,
                offset: const Offset(0, 12), // Deep, soft shadow
              ),
            ],
          ),
          child: Stack(
            children: [
              // --- LEFT SIDE: INFORMATION ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Glass Status Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2), // Glass effect
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          highRisk ? PhosphorIcons.warning(PhosphorIconsStyle.fill) : PhosphorIcons.clock(PhosphorIconsStyle.fill), 
                          color: Colors.white, 
                          size: 14
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Now", 
                          style: GoogleFonts.dmSans(
                            color: Colors.white, 
                            fontSize: 12, 
                            fontWeight: FontWeight.bold
                          )
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24), // Spacing

                  // 2. Big Hero Temperature
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.currentTemp.value,
                        style: GoogleFonts.dmSans(
                          fontSize: 80, // Huge modern font
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 0.9, 
                          letterSpacing: -2,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, left: 4),
                        child: Text(
                          "°C",
                          style: GoogleFonts.dmSans(
                            fontSize: 24, 
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.8)
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 3. Title & Subtitle
                  Text(
                    title,
                    style: GoogleFonts.dmSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subText,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      height: 1.4,
                    ),
                  ),
                ],
              ),

              // --- RIGHT SIDE: VISUAL ---
              Positioned(
                right: -10, // Negative margin allows icon to "bleed" out slightly
                top: 0,
                bottom: 0,
                child: Center(
                  child: SizedBox(
                    width: 160, 
                    height: 160,
                    // Note: Ensure your Lottie scaling fits well within this box
                    child: Transform.scale(
                      scale: 1.3, 
                      child: _getAnimatedIcon(code, size: 160),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }


  Widget _buildTodaySection() {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hourly Forecast',
                style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              GestureDetector(
                onTap: () => _showSevenDayForecastSheet(Get.context!),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '7-Day Outlook >',
                    style: GoogleFonts.dmSans(fontSize: 14, color: Colors.orange.shade800, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Horizontal List
        SizedBox(
          height: 155, // Increased height for modern look
          child: Obx(() => ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: controller.hourlyForecast.length,
            itemBuilder: (context, index) {
              final item = controller.hourlyForecast[index];
              final isNow = index == 0;
              
              // Dynamic Color based on Weather Code
              Color cardColor = _getWeatherColor(item.weatherCode);
              Color textColor = _getWeatherTextColor(item.weatherCode);

              return GestureDetector(
                onTap: () => _showHourlyDetailSheet(context, item), // <--- NEW TRIGGER
                child: Container(
                  width: 75,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                  decoration: BoxDecoration(
                    // Gradient for "Now", Solid for others
                    gradient: isNow 
                      ? LinearGradient(
                          begin: Alignment.topCenter, 
                          end: Alignment.bottomCenter,
                          colors: [cardColor, cardColor.withOpacity(0.8)]
                        ) 
                      : null,
                    color: isNow ? null : cardColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40), // Pill shape
                    border: isNow ? null : Border.all(color: cardColor.withOpacity(0.2)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Time
                      Text(
                        item.time,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: isNow ? Colors.white : Colors.black54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      
                      // Animated Icon
                      SizedBox(
                        height: 45,
                        width: 45,
                        child: _getAnimatedIcon(item.weatherCode, size: 45, timeString: item.time),
                      ),
                      
                      // Temp
                      Text(
                        item.temp,
                        style: GoogleFonts.dmSans(
                          fontSize: 18,
                          color: isNow ? Colors.white : textColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          )),
        ),
      ],
    );
  }

  void _showHourlyDetailSheet(BuildContext context, HourlyItem item) {
    // 1. Define Context Colors
    Color themeColor = _getWeatherColor(item.weatherCode);
    String condition = _getLocalWeatherDesc(item.weatherCode);
    
    // 2. USE REAL DATA (No more mocks!)
    double rainProb = item.rainChance.toDouble(); 
    double humidity = item.humidity.toDouble();
    
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),

              // --- HEADER SECTION ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Forecast for ${item.time}", 
                        style: GoogleFonts.dmSans(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.bold)
                      ),
                      Text(
                        condition, 
                        style: GoogleFonts.dmSans(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: themeColor.withOpacity(0.1), shape: BoxShape.circle),
                    child: SizedBox(
                      height: 50, width: 50,
                      child: _getAnimatedIcon(item.weatherCode, size: 50),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),

              // --- VITAL SIGNS (Circular Gauges) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // 1. Rain Gauge
                  _buildCircularGauge(
                    title: "Rain Chance",
                    value: rainProb,
                    color: Colors.blue,
                    icon: Icons.water_drop,
                  ),
                  // 2. Humidity Gauge
                  _buildCircularGauge(
                    title: "Humidity",
                    value: humidity,
                    color: Colors.orange,
                    icon: Icons.wb_sunny,
                  ),
                  // 3. Wind (New Addition since we have real data)
                  Column(
                    children: [
                      Container(
                        height: 80, width: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.teal.withOpacity(0.2), width: 8),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.air, size: 20, color: Colors.teal),
                              Text("${item.windSpeed.round()}", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text("Wind (km/h)", style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w600)),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 32),

              // --- LAYMAN ADVICE CARD ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: themeColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: themeColor, size: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "What to expect:",
                            style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: themeColor),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            // You can now refine this function to use rainChance too if you want
                            _generateHourlyAdvice(item.weatherCode, item.temp),
                            style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              
              // Close
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text("Okay", style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // --- COLOR LOGIC ---
  Color _getWeatherColor(int code) {
    if (code <= 1) return Colors.orange; // Sunny
    if (code <= 3) return Colors.blueGrey; // Cloudy
    if (code <= 48) return Colors.teal; // Fog
    if (code <= 67) return Colors.blue; // Rain
    if (code <= 77) return Colors.cyan; // Snow
    if (code >= 95) return Colors.deepPurple; // Storm
    return Colors.blue;
  }

  Color _getWeatherTextColor(int code) {
    if (code <= 1) return Colors.orange.shade900;
    if (code <= 3) return Colors.blueGrey.shade800;
    return Colors.blue.shade900;
  }

  // --- TEXT LOGIC ---
  String _generateHourlyAdvice(int code, String tempStr) {
    double temp = double.tryParse(tempStr.replaceAll('°', '')) ?? 30;
    
    if (code >= 95) return "Stay indoors. Thunderstorms and lightning are likely.";
    if (code >= 60) return "It will be wet. Carry an umbrella if you are moving around.";
    if (code >= 50) return "Expect light drizzle. Surfaces might be slippery.";
    if (code <= 1 && temp > 32) return "Clear skies but very hot. Drink water.";
    if (code <= 1) return "Perfect weather. Great for walking or outdoor tasks.";
    if (code <= 3) return "Cloudy and calm. Comfortable for commuting.";
    
    return "Weather conditions are moderate.";
  }

  // --- HELPER: Circular Gauge Widget ---
   Widget _buildCircularGauge({
    required String title, 
    required double value, 
    required Color color, 
    required IconData icon,
    bool isTemp = false // <--- Add this param
  }) {
    // If it's temp, we assume max 50C for the visual circle. If percent, max 100.
    double visualValue = isTemp ? (value / 50) : (value / 100); 

    return Column(
      children: [
        SizedBox(
          height: 90, width: 90, // Slightly bigger
          child: Stack(
            children: [
              Center(
                child: SizedBox(
                  height: 90, width: 90,
                  child: CircularProgressIndicator(
                    value: visualValue,
                    strokeWidth: 10,
                    backgroundColor: color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    strokeCap: StrokeCap.round,
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 24, color: color),
                    Text(
                      "${value.toInt()}${isTemp ? '°' : '%'}", // Add symbol dynamically
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 18)
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(title, style: GoogleFonts.dmSans(fontSize: 14, color: Colors.grey[700], fontWeight: FontWeight.w600)),
      ],
    );
  }

 void _showSevenDayForecastSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 24),
              
              Text("7-Day Outlook", style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("Rain probability & temperature trend", style: GoogleFonts.dmSans(color: Colors.grey[600])),
              
              const SizedBox(height: 32),

              // --- 1. RAIN CHANCE GRAPH (Unchanged) ---
              Text("CHANCE OF RAIN", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange[800])),
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: Obx(() {
                  if (controller.tenDayRainChance.isEmpty) return const Center(child: Text("Loading chart..."));
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(
                      controller.tenDayRainChance.length > 7 ? 7 : controller.tenDayRainChance.length, 
                      (index) {
                      int chance = controller.tenDayRainChance[index];
                      double barHeight = (chance / 100) * 100;
                      if (barHeight < 5) barHeight = 5;

                      String dayLabel = "Day ${index+1}";
                      if (index < controller.dailyForecast.length) {
                        dayLabel = controller.dailyForecast[index].day;
                      }

                      // Dynamic Bar Color
                      Color barColor = chance > 60 ? Colors.red : (chance > 30 ? Colors.orange : Colors.green);

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text("$chance%", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Container(
                            width: 12,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: barColor.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(4)
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(dayLabel, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      );
                    }),
                  );
                }),
              ),

              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),

              // --- 2. DAILY BREAKDOWN (UPDATED) ---
              Text("DAILY BREAKDOWN", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[800])),
              const SizedBox(height: 16),
              
              Obx(() => Column(
                // Use .asMap() to get the index so we can look up the rain chance
                children: controller.dailyForecast.asMap().entries.map((entry) {
                  int index = entry.key;
                  DailyItem item = entry.value;
                  
                  // Get Rain Probability for this specific day
                  int rainProb = 0;
                  if (index < controller.tenDayRainChance.length) {
                    rainProb = controller.tenDayRainChance[index];
                  }

                  // COLOR LOGIC: Red (High) -> Yellow (Med) -> Green (Low)
                  Color bgColor;
                  Color borderColor;
                  if (rainProb > 60) {
                    bgColor = Colors.red.shade50;
                    borderColor = Colors.red.shade200;
                  } else if (rainProb > 30) {
                    bgColor = Colors.orange.shade50;
                    borderColor = Colors.orange.shade200;
                  } else {
                    bgColor = Colors.green.shade50;
                    borderColor = Colors.green.shade200;
                  }

                  // Get Text Description
                  String weatherCondition = _getLocalWeatherDesc(item.weatherCode);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        // Lottie Icon
                        SizedBox(
                          width: 40, height: 40,
                          child: _getAnimatedIcon(item.weatherCode, size: 40)
                        ),
                        const SizedBox(width: 16),
                        
                        // Date & Temp
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.day, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                              const SizedBox(height: 4),
                              Text("${item.min} / ${item.max}", style: GoogleFonts.dmSans(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),

                        // Condition & Rain Prob
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              weatherCondition, 
                              style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: borderColor.withOpacity(0.5))
                              ),
                              child: Text(
                                "$rainProb% Rain", 
                                style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Helper to translate code to text (Add this inside the class if not already there)
  String _getLocalWeatherDesc(int code) {
    if (code <= 1) return "Clear Sky";
    if (code <= 3) return "Cloudy";
    if (code <= 48) return "Foggy";
    if (code <= 55) return "Drizzle";
    if (code <= 65) return "Rain";
    if (code <= 77) return "Snow";
    if (code <= 82) return "Heavy Showers";
    if (code <= 99) return "Stormy";
    return "Variable";
  }


  Widget _buildDailyForecastSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            '5-DAY OUTLOOK',
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          
          // The Card Container
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Obx(() => Column(
              children: controller.dailyForecast.asMap().entries.map((entry) {
                int index = entry.key;
                DailyItem item = entry.value;
                
                // Get Rain Chance for this specific day (matching index)
                int rainProb = 0;
                if (index < controller.tenDayRainChance.length) {
                  rainProb = controller.tenDayRainChance[index];
                }

                return _buildDailyForecastItem(context, item, rainProb, index == controller.dailyForecast.length - 1);
              }).toList(),
            )),
          ),
        ],
      ),
    );
  }

   Widget _buildDailyForecastItem(BuildContext context, DailyItem item, int rainProb, bool isLast) {
    // 1. Parse Temp Strings to Doubles for Visual Bar
    double min = double.tryParse(item.min.replaceAll('°', '')) ?? 20;
    double max = double.tryParse(item.max.replaceAll('°', '')) ?? 30;
    
    // Normalize for bar width (assuming range 15°C to 40°C for Ghana context)
    double rangeStart = (min - 15) / (40 - 15); 
    double rangeWidth = (max - min) / (40 - 15); 

    return GestureDetector(
      onTap: () => _showDailyDetailSheet(context, item, rainProb), // <--- CLICK ACTION
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          border: isLast ? null : Border(bottom: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          children: [
            // A. Day Name & Rain Tag
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.day,
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  if (rainProb > 30) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "$rainProb% Rain",
                        style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    )
                  ]
                ],
              ),
            ),

            // B. Animated Icon
            SizedBox(
              width: 40,
              height: 40,
              child: _getAnimatedIcon(item.weatherCode, size: 40),
            ),
            const SizedBox(width: 16),

            // C. Visual Temp Bar (The Modern Touch)
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  // Text Values
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("${min.round()}°", style: GoogleFonts.dmSans(fontSize: 13, color: Colors.grey[600])),
                      Text("${max.round()}°", style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // The Bar
                  Container(
                    height: 6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment(rangeStart * 2 - 1, 0), // Convert 0..1 to -1..1 alignment
                          child: FractionallySizedBox(
                            widthFactor: rangeWidth < 0.1 ? 0.1 : rangeWidth, // Min width cap
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Colors.green, Colors.orange]),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 12),
            Icon(Icons.chevron_right_rounded, color: Colors.grey[300], size: 20),
          ],
        ),
      ),
    );
  }

 Widget _buildLifestyleSection() {
    return Obx(() {
      if (controller.lifestyleTips.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header (Clean, no button)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              "Daily Planner",
              style: GoogleFonts.dmSans(
                fontSize: 18, 
                fontWeight: FontWeight.bold, 
                color: Colors.black87
              ),
            ),
          ),
          
          // 2. Clickable Horizontal List
          SizedBox(
            height: 120, 
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: controller.lifestyleTips.length,
              itemBuilder: (context, index) {
                final tip = controller.lifestyleTips[index];
                
                // Color Logic
                Color bg, textC, borderC;
                switch (tip['color']) {
                  case 'red':
                    bg = Colors.red.shade50; textC = Colors.red.shade900; borderC = Colors.red.shade100; break;
                  case 'green':
                    bg = Colors.green.shade50; textC = Colors.green.shade900; borderC = Colors.green.shade100; break;
                  case 'orange': default:
                    bg = Colors.orange.shade50; textC = Colors.orange.shade900; borderC = Colors.orange.shade100; break;
                }

                // WRAP CONTAINER IN GESTURE DETECTOR
                return GestureDetector(
                  onTap: () => _showLifestyleDetailSheet(context, tip), // <--- DIRECT CLICK
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderC),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animated Icon
                        BouncingEmoji(emoji: tip['icon'] ?? '', size: 32),
                        const SizedBox(height: 8),
                        // Title
                        Text(
                          tip['title'] ?? '', 
                          style: GoogleFonts.dmSans(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)
                        ),
                        const SizedBox(height: 4),
                        // Status
                        Text(
                          tip['status'] ?? '', 
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.bold, color: textC)
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }

Widget _buildWeatherDetailsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEATHER DETAILS',
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          
          // CRITICAL FIX: Added Obx() here to listen for data updates!
          Obx(() {
            if (controller.weatherDetails.isEmpty) {
              return const SizedBox.shrink(); // Hide if empty
            }
            
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: controller.weatherDetails
                  .map((detail) => _buildWeatherDetailCard(detail))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

   Widget _buildWeatherDetailCard(WeatherDetailItem detail) {
    // 1. Determine Color Theme based on title
    Color themeColor;
    if (detail.title.contains("Humidity")) themeColor = Colors.blue;
    else if (detail.title.contains("Wind")) themeColor = Colors.teal;
    else if (detail.title.contains("UV")) themeColor = Colors.orange;
    else themeColor = Colors.indigo; // Rain Vol

    return GestureDetector(
      onTap: () => _showDetailMetricsSheet(Get.context!, detail, themeColor),
      child: Container(
        // clipped to prevent circle from spilling out if you wanted that
        clipBehavior: Clip.antiAlias, 
        decoration: BoxDecoration(
          color: themeColor.withOpacity(0.08), 
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: themeColor.withOpacity(0.15)),
        ),
        child: Stack(
          children: [
            // Decorative Circle
            Positioned(
              right: -15,
              top: -15,
              child: Container(
                height: 70, width: 70,
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // MAIN CONTENT - FIXED LAYOUT
            Padding(
              // Reduced padding from 16 to 12 to save space
              padding: const EdgeInsets.all(12.0), 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 1. Header: Icon + Title
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6), // Reduced padding inside circle
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: themeColor.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))
                          ]
                        ),
                        child: Icon(detail.icon, color: themeColor, size: 16), // Slightly smaller icon
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          detail.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: themeColor.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // 2. Value Row (Wrapped in FittedBox to prevent overflow)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          detail.value,
                          style: GoogleFonts.dmSans(
                            fontSize: 24, // Reduced from 28 to 24 for safety
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                            height: 1.0, // Tighter line height
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          detail.unit,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ============================================================================
  // ANIMATION HELPER
  // ============================================================================
  Widget _getAnimatedIcon(int code, {double size = 100, String? timeString}) {
    String animFile;
    bool isNight = false;
    if (timeString != null && timeString != "Now") {
      try {
        int hour = int.parse(timeString.split(":")[0]);
        if (hour >= 18 || hour < 6) isNight = true; 
      } catch (e) { /* fallback */ }
    } else {
      int currentHour = DateTime.now().hour;
      if (currentHour >= 18 || currentHour < 6) isNight = true;
    }

    switch (code) {
      case 0:  case 1: 
        animFile = isNight ? 'assets/anim/clear-night.json' : 'assets/anim/clear-day.json';
        break;
      case 2: 
        animFile = isNight ? 'assets/anim/partly-cloudy-night.json' : 'assets/anim/partly-cloudy-day.json';
        break;
      case 3: 
        animFile = isNight ? 'assets/anim/overcast-night.json' : 'assets/anim/overcast-day.json';
        break;
      case 45: case 48:
        animFile = isNight ? 'assets/anim/fog-night.json' : 'assets/anim/fog-day.json';
        break;
      case 51: case 53: case 55:
        animFile = 'assets/anim/drizzle.json';
        break;
      case 61: case 63: case 65: case 80: case 81: case 82:
        animFile = 'assets/anim/rain.json';
        break;
      case 95: case 96: case 99:
        animFile = isNight ? 'assets/anim/thunderstorms-night.json' : 'assets/anim/thunderstorms-day.json';
        break;
      default:
        animFile = isNight ? 'assets/anim/clear-night.json' : 'assets/anim/clear-day.json';
    }

    return Lottie.asset(
      animFile,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(Icons.wb_sunny, size: size, color: Colors.orange), 
    );
  }

  void _showDailyDetailSheet(BuildContext context, DailyItem item, int rainProb) {
    // 1. Theme Logic
    Color themeColor = _getWeatherColor(item.weatherCode);
    String condition = _getLocalWeatherDesc(item.weatherCode);
    double maxTemp = double.tryParse(item.max.replaceAll('°', '')) ?? 30;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            // Handle
            const SizedBox(height: 16),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.day, style: GoogleFonts.dmSans(fontSize: 32, fontWeight: FontWeight.bold)),
                      Text("Daily Report", style: GoogleFonts.dmSans(fontSize: 16, color: Colors.grey[600])),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: themeColor.withOpacity(0.1), shape: BoxShape.circle),
                    child: SizedBox(
                      height: 60, width: 60,
                      child: _getAnimatedIcon(item.weatherCode, size: 60),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // 1. "LAYMAN" ADVICE CARD
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: themeColor.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.tips_and_updates_outlined, color: themeColor),
                              const SizedBox(width: 8),
                              Text("SMART ADVICE", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, color: themeColor)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _generateDailyAdvice(rainProb, maxTemp), // <--- Custom advice logic below
                            style: GoogleFonts.dmSans(fontSize: 18, height: 1.4, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),

                    // 2. VITAL SIGNS (Pie Charts)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCircularGauge(
                          title: "Rain Probability",
                          value: rainProb.toDouble(),
                          color: Colors.blue,
                          icon: Icons.umbrella,
                        ),
                        _buildCircularGauge(
                          title: "Max Temp",
                          value: maxTemp, // Scaled for visual (e.g., out of 50)
                          color: Colors.orange,
                          icon: Icons.thermostat,
                          isTemp: true, // Helper flag
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // 3. SUN & MOON (Simple Modern Row)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildAstroItem("Sunrise", "6:00 AM", Icons.wb_sunny_outlined, Colors.orange),
                          Container(width: 1, height: 40, color: Colors.grey.shade300),
                          _buildAstroItem("Sunset", "6:15 PM", Icons.nights_stay_outlined, Colors.purple),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // --- Helper for Astro Row ---
  Widget _buildAstroItem(String label, String time, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600])),
            Text(time, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  // --- Logic for Daily Advice Text ---
  String _generateDailyAdvice(int rain, double maxTemp) {
    if (rain > 70) return "It's going to be a very wet day. Plan indoor activities and check drainage around your home.";
    if (rain > 40) return "Keep an umbrella handy. Showers are likely, but you might see some sun breaks.";
    if (maxTemp > 33) return "Prepare for a scorcher! It will be very hot. Stay hydrated and avoid noon sun.";
    if (maxTemp < 25) return "A cooler day ahead. You might need a light jacket or sweater in the morning.";
    return "Looks like a beautiful day! Great conditions for outdoor work, travel, or laundry.";
  }

void _showDetailedDailyReport(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.90, // Almost full screen
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            // 1. Drag Handle
            const SizedBox(height: 16),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            
            // 2. Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Today's Insight", style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close_rounded, color: Colors.grey)),
                ],
              ),
            ),

            // 3. Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- A. AI SUMMARY CARD (The "Story") ---
                    _buildAiSummaryCard(),
                    const SizedBox(height: 24),

                    // --- B. RISK VITAL SIGNS (Flood, Heat, Wind) ---
                    Text("RISK LEVELS", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[500], letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    _buildRiskGrid(),
                    const SizedBox(height: 32),

                    // --- C. SUN & DAYLIGHT CYCLE ---
                    Text("DAYLIGHT CYCLE", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[500], letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    _buildSunCycleCard(),
                    const SizedBox(height: 32),

                    // --- D. HOURLY TRENDS (Temp + Rain Graph) ---
                    Text("HOURLY TRENDS", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[500], letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    _buildHourlyTrendGraph(),
                    
                    const SizedBox(height: 40), // Bottom padding
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // =================================================================
  // 🧩 SUB-WIDGETS FOR THE SHEET
  // =================================================================

  Widget _buildAiSummaryCard() {
    return Obx(() {
      if (controller.aiAdvisoryList.isEmpty) return const SizedBox.shrink();
      
      // Get the top advice
      var advice = controller.aiAdvisoryList[0];
      Color bg = advice['type'] == 'danger' ? Colors.red.shade50 : (advice['type'] == 'warning' ? Colors.orange.shade50 : Colors.green.shade50);
      Color border = advice['type'] == 'danger' ? Colors.red.shade100 : (advice['type'] == 'warning' ? Colors.orange.shade100 : Colors.green.shade100);
      Color textC = advice['type'] == 'danger' ? Colors.red.shade900 : (advice['type'] == 'warning' ? Colors.deepOrange : Colors.green.shade900);
      IconData icon = advice['type'] == 'danger' ? Icons.warning_amber_rounded : (advice['type'] == 'warning' ? Icons.info_outline : Icons.check_circle_outline);

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: textC, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(advice['title'] ?? "Advisory", style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold, color: textC)),
                  const SizedBox(height: 6),
                  Text(advice['message'] ?? "", style: GoogleFonts.dmSans(fontSize: 15, color: textC.withOpacity(0.8), height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRiskGrid() {
    return Obx(() {
      // Parse Data
      int rain = int.tryParse(controller.rainChance.value) ?? 0;
      double pastRain = controller.last24hRain.value;
      double temp = double.tryParse(controller.currentTemp.value.replaceAll('°', '')) ?? 30.0;
      int uv = controller.currentUvIndex.value;

      // 1. FLOOD RISK LOGIC
      String floodStatus = "Low";
      Color floodColor = Colors.green;
      if (rain > 60 && pastRain > 20) { floodStatus = "High"; floodColor = Colors.red; }
      else if (rain > 50) { floodStatus = "Moderate"; floodColor = Colors.orange; }

      // 2. HEAT STRESS LOGIC
      String heatStatus = "Comfy";
      Color heatColor = Colors.green;
      if (temp > 33) { heatStatus = "Extreme"; heatColor = Colors.red; }
      else if (temp > 30) { heatStatus = "Hot"; heatColor = Colors.orange; }

      // 3. UV LOGIC
      String uvStatus = "Safe";
      Color uvColor = Colors.green;
      if (uv > 8) { uvStatus = "Burn Risk"; uvColor = Colors.red; }
      else if (uv > 5) { uvStatus = "High"; uvColor = Colors.orange; }

      return Row(
        children: [
          Expanded(child: _buildRiskCard("Flood Risk", floodStatus, floodColor, Icons.water_drop_outlined)),
          const SizedBox(width: 12),
          Expanded(child: _buildRiskCard("Heat Stress", heatStatus, heatColor, Icons.thermostat)),
          const SizedBox(width: 12),
          Expanded(child: _buildRiskCard("UV Rays", uvStatus, uvColor, Icons.wb_sunny_outlined)),
        ],
      );
    });
  }

  Widget _buildRiskCard(String title, String status, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(status, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildSunCycleCard() {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.blue.shade50.withOpacity(0.5),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [Icon(Icons.wb_twilight, size: 16, color: Colors.orange), SizedBox(width: 4), Text("Sunrise", style: GoogleFonts.dmSans(color: Colors.grey))]),
                    Text(controller.sunriseTime.value, style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                // Visual Arc (Simplified for no-dependency)
                Expanded(
                  child: Container(
                    height: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomPaint(
                      painter: SunArcPainter(),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(children: [Text("Sunset", style: GoogleFonts.dmSans(color: Colors.grey)), SizedBox(width: 4), Icon(Icons.nights_stay_outlined, size: 16, color: Colors.purple)]),
                    // NOTE: You might need to parse sunset similar to sunrise in your controller logic
                    Text(controller.daylightDuration.value.replaceAll(RegExp(r'.* '), ''), style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold)), // Placeholder logic
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text("Daylight Duration: ${controller.daylightDuration.value}", style: GoogleFonts.dmSans(fontSize: 13, color: Colors.blue[800], fontWeight: FontWeight.w600)),
          ],
        ),
      );
    });
  }

  Widget _buildHourlyTrendGraph() {
    return SizedBox(
      height: 180,
      child: Obx(() => ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: controller.hourlyForecast.length > 12 ? 12 : controller.hourlyForecast.length, // Show next 12 hours
        itemBuilder: (context, index) {
          final item = controller.hourlyForecast[index];
          // Mocking rain chance per hour for visual (Use real hourly prob if available in your HourlyItem model)
          // Since HourlyItem currently has: time, temp, icon, code. We use code to estimate bar height for visual demo.
          bool isRainy = item.weatherCode >= 51;
          double barHeight = isRainy ? 60 : 10;
          Color barColor = isRainy ? Colors.blue : Colors.orange.shade200;

          return Container(
            width: 60,
            margin: const EdgeInsets.only(right: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Temp Line Point (Visual)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.orange.shade50, shape: BoxShape.circle),
                  child: Text(item.temp.replaceAll('°', ''), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                // Rain Bar
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Tooltip(
                      message: isRainy ? "High chance of rain" : "Low chance of rain",
                      triggerMode: TooltipTriggerMode.tap,
                      child: Container(
                        width: 8,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(item.time, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey)),
              ],
            ),
          );
        },
      )),
    );
  }

void _showLifestyleDetailSheet(BuildContext context, Map<String, dynamic> tip) {
    // 1. Setup Colors & Context based on the tip type
    Color themeColor;
    Color bg;
    IconData statusIcon;
    
    switch (tip['color']) {
      case 'red':
        themeColor = const Color(0xFFD32F2F);
        bg = const Color(0xFFFFEBEE);
        statusIcon = Icons.cancel_outlined;
        break;
      case 'green':
        themeColor = const Color(0xFF2E7D32);
        bg = const Color(0xFFE8F5E9);
        statusIcon = Icons.check_circle_outline;
        break;
      case 'orange':
      default:
        themeColor = const Color(0xFFEF6C00);
        bg = const Color(0xFFFFF3E0);
        statusIcon = Icons.warning_amber_rounded;
        break;
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 32),

              // 1. BIG ANIMATED ICON
              Container(
                height: 100, width: 100,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Center(
                  child: BouncingEmoji(emoji: tip['icon'] ?? '', size: 50),
                ),
              ),
              const SizedBox(height: 24),

              // 2. STATUS TITLE
              Text(
                tip['status']?.toUpperCase() ?? "UNKNOWN",
                style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.bold, color: themeColor, letterSpacing: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                "Recommendation for ${tip['title']}",
                style: GoogleFonts.dmSans(fontSize: 16, color: Colors.grey[600]),
              ),

              const SizedBox(height: 32),

              // 3. "THE WHY" (Weather Context)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("THE WEATHER FACTOR", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[500])),
                    const SizedBox(height: 12),
                    Text(
                      _generateLaymanExplanation(tip['title'], tip['color']),
                      style: GoogleFonts.dmSans(fontSize: 16, color: Colors.black87, height: 1.5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 4. "WHAT TO DO" (Actionable Advice)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: themeColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: themeColor, size: 20),
                        const SizedBox(width: 8),
                        Text("SMART ACTION", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: themeColor)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tip['desc'] ?? "No specific advice.",
                      style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Close Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text("Got it", style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ----------------------------------------------------------------
  // 🧠 LAYMAN EXPLANATION GENERATOR
  // ----------------------------------------------------------------
  String _generateLaymanExplanation(String category, String color) {
    // We fetch real data to make the explanation accurate
    int rain = int.tryParse(controller.rainChance.value) ?? 0;
    String hum = controller.humidity.value;
    String temp = controller.currentTemp.value;

    if (category == "Laundry") {
      if (color == "green") return "The air is dry and warm ($temp°C). Moisture will evaporate quickly from fabrics.";
      if (color == "red") return "There is a high chance of rain ($rain%). Your clothes will likely get wet again before they dry.";
      return "Humidity is high ($hum%). The air is 'heavy' with water, so clothes will take a long time to dry.";
    }
    
    if (category == "Car Wash") {
      if (color == "green") return "No rain is expected soon. Your car will stay clean and shiny for days.";
      return "Rain is coming ($rain% chance). Mud and dirty water will splash on your car immediately after washing.";
    }

    if (category == "Mosquito") {
      if (color == "red") return "It is warm and humid ($hum%). These are the perfect breeding conditions for mosquitoes.";
      return "Conditions are cooler or drier, making mosquito activity less intense today.";
    }

    if (category.contains("Work") || category.contains("Site")) {
      if (color == "red") return "Conditions are unsafe due to extreme heat.";
      if (color == "orange") return "It is very hot ($temp°C). Working outside carries a risk of heat exhaustion.";
      return "Weather is calm and mild. Perfect for outdoor labor.";
    }

    return "Current weather conditions directly affect this activity based on temperature, rain, and humidity.";
  }
 
 void _showDetailMetricsSheet(BuildContext context, WeatherDetailItem detail, Color color) {
    // Parse value for the gauge
    double val = double.tryParse(detail.value.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
    
    // Generate context text
    String explanation = _getMetricExplanation(detail.title, val);
    String advice = _getMetricAdvice(detail.title, val);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),

              // 1. Hero Metric Display
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Icon(detail.icon, size: 40, color: color),
                    const SizedBox(height: 8),
                    Text(
                      "${detail.value}${detail.unit}",
                      style: GoogleFonts.dmSans(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    Text(detail.title.toUpperCase(), style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: color, letterSpacing: 1.5)),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 2. The "What does this mean?" Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded, size: 18, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text("WHAT DOES THIS MEAN?", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600])),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      explanation,
                      style: GoogleFonts.dmSans(fontSize: 16, height: 1.5, color: Colors.black87),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 3. The "Pro Tip" Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, size: 18, color: color),
                        const SizedBox(width: 8),
                        Text("PRO TIP", style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      advice,
                      style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, height: 1.5, color: Colors.black87),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              
              // Close
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text("Got it", style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
  // --- TEXT GENERATORS ---
  String _getMetricExplanation(String title, double value) {
    if (title.contains("Humidity")) {
      if (value < 40) return "The air is very dry. Your skin might feel dry and itchy.";
      if (value > 70) return "The air is holding a lot of moisture. It will feel hotter than the actual temperature (muggy).";
      return "The humidity is at a comfortable level for most people.";
    }
    if (title.contains("Wind")) {
      if (value > 20) return "It's quite windy. Loose objects might blow away.";
      if (value > 10) return "There is a gentle breeze. It feels refreshing.";
      return "The air is very still. Smoke or dust might linger.";
    }
    if (title.contains("UV")) {
      if (value > 7) return "The sun's rays are very strong and can damage skin quickly.";
      if (value > 3) return "Moderate risk of harm from unprotected sun exposure.";
      return "Low danger from the sun's UV rays.";
    }
    if (title.contains("Rain")) {
      return "This is the total amount of liquid water expected to accumulate on the ground today.";
    }
    return "This metric helps measure current weather intensity.";
  }

  String _getMetricAdvice(String title, double value) {
    if (title.contains("Humidity")) {
      if (value < 40) return "Drink water and maybe use a moisturizer.";
      if (value > 70) return "Stay hydrated. Sweat won't evaporate easily to cool you down.";
      return "Enjoy the comfortable air!";
    }
    if (title.contains("Wind")) {
      if (value > 20) return "Secure outdoor furniture and drive carefully.";
      return "Open windows if the air is fresh.";
    }
    if (title.contains("UV")) {
      if (value > 3) return "Wear sunscreen and a hat if you go outside.";
      return "It's safe to be outside without heavy protection.";
    }
    return "Check forecasts regularly for updates.";
  }

}



