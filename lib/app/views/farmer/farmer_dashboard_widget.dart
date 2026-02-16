import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/data/model/hourlyItem.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';  
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FarmerDashboardWidget extends GetView<HomeController> {
  const FarmerDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===============================================
        // 1. GLASSMORPHIC WEATHER CARD (Animated)
        // =============================================== 
        GestureDetector(
          onTap: () => _showMainWeatherDetails(context),
          child: _buildMainWeatherCard(),
        ),

        const SizedBox(height: 20),

        // ===============================================
        // 2. FARM ACTION ADVISORY (Do Not Spray)
        // ===============================================
        _buildActionCard(),

        const SizedBox(height: 24),

        // ===============================================
        // 3. FORECAST TABS
        // ===============================================
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              _buildTab("Daily", 0),
              _buildTab("10-Day Rain", 1),
              _buildTab("Season", 2),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // ===============================================
        // 4. DYNAMIC CONTENT AREA
        // ===============================================
        Obx(() => AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildForecastContent(controller.farmerTabIndex.value),
            )),

        const SizedBox(height: 32),

        // ===============================================
        // 5. FARM STATUS GRID
        // ===============================================
        Text(
          "Field Conditions",
          style: GoogleFonts.dmSans(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),

       // Soil Moisture (Clickable)
        GestureDetector(
          onTap: () => _showSoilDetails(context),
          child: _buildSoilMoistureCard(),
        ),

        const SizedBox(height: 16),

        // Field Conditions Row
         Obx(() => Row(
              children: [
                _buildMiniCard(
                  "Drying Index",
                  controller.dryingCondition.value,
                  PhosphorIcons.sunDim(PhosphorIconsStyle.fill),
                  controller.dryingColor.value,
                  controller.dryingMessage.value,
                  () => _showDryingDetails(context), // Pass Tap Action
                ),
                const SizedBox(width: 12),
                _buildMiniCard(
                  "Pest Risk",
                  controller.pestRisk.value,
                  PhosphorIcons.bug(PhosphorIconsStyle.fill),
                  controller.pestColor.value,
                  controller.pestMessage.value,
                  () => _showPestDetails(context), // Pass Tap Action
                ),
              ],
            )),
        const SizedBox(height: 24),
       // Spraying (Clickable)
        GestureDetector(
          onTap: () => _showSprayingDetails(context),
          child: _buildSprayingWindow(),
        ),
        const SizedBox(height: 16),
        // Sunlight (Clickable)
        GestureDetector(
          onTap: () => _showSunlightDetails(context),
          child: _buildSunlightCard(),
        ),
        const SizedBox(height: 16),
       // Rain Audit (Clickable)
        GestureDetector(
          onTap: () => _showRainAuditDetails(context),
          child: _buildRainAccumulationCard(),
        ),

        const SizedBox(height: 40),
      ],
    );



    
  }



  // ============================================================================
  // WIDGET IMPLEMENTATIONS
  // ============================================================================
 Widget _buildMainWeatherCard() {
    return Obx(() {
      // 1. Determine Gradient based on Rain Chance
      int chance = int.tryParse(controller.rainChance.value) ?? 0;
      List<Color> gradientColors;

      if (chance >= 80) {
        // 🔴 RED (High Risk)
        gradientColors = [const Color(0xFFC62828), const Color(0xFFEF5350)]; 
      } else if (chance >= 60) {
        // 🟡 GOLD/AMBER (Caution) - Darker gold for text readability
        gradientColors = [const Color(0xFFF57F17), const Color(0xFFFFB74D)]; 
      } else {
        // 🟢 GREEN (Safe)
        gradientColors = [const Color(0xFF2E7D32), const Color(0xFF40916C)]; 
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          // Apply Dynamic Gradient
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.4), // Shadow matches card color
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
                    // 1. LIVE TEMPERATURE
                    Obx(() => Text(
                          "${controller.currentTemp.value}°C",
                          style: GoogleFonts.dmSans(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )),
                    // 2. LIVE DESCRIPTION
                    Obx(() => Text(
                          controller.weatherDesc.value,
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        )),
                  ],
                ),

                // 3. LIVE ANIMATED ICON
                Obx(() => Transform.translate(
                      offset: const Offset(10, -10),
                      child: _getAnimatedIcon(
                        controller.weatherIconCode.value,
                        size: 140,
                      ),
                    )),
              ],
            ),
            const SizedBox(height: 20),

            // 4. LIVE STATUS PILL (Updated to show Rain Chance if high)
            Obx(() {
              bool isSafe = controller.isSprayingSafe.value;
              // If rain chance is high, override the label to show percentage
              String label = chance >= 60 
                  ? "Rain Risk Now: $chance%" 
                  : (isSafe ? "Rain Risk Now: $chance%" : "Rain Risk Now: $chance%");
              
              IconData icon = chance >= 60 
                  ? PhosphorIcons.umbrella(PhosphorIconsStyle.fill) 
                  : (isSafe ? Icons.eco : Icons.warning_amber_rounded);
              
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );
    });
  }
  
   // --- HELPER: WMO Code + Time -> Bas Milius Lottie Animation ---
  Widget _getAnimatedIcon(int code, {double size = 120, String? timeString}) {
    String animFile;
    
    // 1. Determine Day vs Night
    // Default to "Day" unless we prove otherwise
    bool isNight = false;

    if (timeString != null) {
      // Logic for Daily Forecast Strip (e.g., timeString = "19:00")
      try {
        int hour = int.parse(timeString.split(":")[0]);
        if (hour >= 18 || hour < 6) isNight = true; 
      } catch (e) { /* Fallback to day if parse fails */ }
    } else {
      // Logic for Main Card (Current Time)
      int currentHour = DateTime.now().hour;
      if (currentHour >= 18 || currentHour < 6) isNight = true;
    }

    // 2. Map Codes (Day & Night Variations)
    switch (code) {
      case 0:  case 1: // Clear Sky
        animFile = isNight ? 'assets/anim/clear-night.json' : 'assets/anim/clear-day.json';
        break;
      
      case 2: // Partly Cloudy
        animFile = isNight ? 'assets/anim/partly-cloudy-night.json' : 'assets/anim/partly-cloudy-day.json';
        break;
      
      case 3: // Overcast
        animFile = isNight ? 'assets/anim/overcast-night.json' : 'assets/anim/overcast-day.json';
        break;
      
      case 45: // Fog
      case 48:
        animFile = isNight ? 'assets/anim/fog-night.json' : 'assets/anim/fog-day.json';
        break;
      
      case 51: case 53: case 55: // Drizzle
        animFile = 'assets/anim/drizzle.json'; // Bas Milius often uses same for drizzle, but check if you have 'drizzle-night'
        break;
      
      case 61: case 63: case 65: // Rain
      case 80: case 81: case 82:
        animFile = isNight ? 'assets/anim/rain.json' : 'assets/anim/rain.json'; // Usually universal, but can map to 'partly-cloudy-night-rain.json'
        break;
      
      case 95: case 96: case 99: // Thunderstorm
        animFile = isNight ? 'assets/anim/thunderstorms-night.json' : 'assets/anim/thunderstorms-day.json';
        break;
        
      default:
        animFile = isNight ? 'assets/anim/clear-night.json' : 'assets/anim/clear-day.json';
    }

    // Safety: Verify file exists in your provided list. 
   
    return Lottie.asset(
      animFile,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }

  Widget _buildActionCard() {
    return Obx(() {
      bool isSafe = controller.isSprayingSafe.value;
      String title = controller.sprayingStatus.value;
      String message = controller.sprayingMessage.value;

      Color bgColor = isSafe ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0);
      Color borderColor = isSafe ? Colors.green : Colors.orange;
      Color iconBg = isSafe ? Colors.green : Colors.orange;
      Color textColor = isSafe ? Colors.green[900]! : Colors.orange[900]!;
      IconData icon = isSafe
          ? PhosphorIcons.sprayBottle(PhosphorIconsStyle.bold)
          : PhosphorIcons.handPalm(PhosphorIconsStyle.bold);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: GoogleFonts.dmSans(
                      color: Colors.brown[800],
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _buildSoilMoistureCard() {
    return Obx(() {
      double rawValue = controller.soilMoisture.value;
      double displayValue = rawValue.clamp(0.0, 1.0);
      int percent = (displayValue * 100).round();

      String status;
      Color statusColor;
      String advice;

      if (displayValue < 0.20) {
        status = "Dry";
        statusColor = Colors.orange;
        advice = "Soil moisture is low. Irrigation recommended.";
      } else if (displayValue < 0.45) {
        status = "Optimal";
        statusColor = Colors.green;
        advice = "Perfect conditions for nutrient absorption.";
      } else {
        status = "Saturated";
        statusColor = Colors.blue;
        advice = "Soil waterlogged. Check drainage.";
      }

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Soil Moisture",
                    style: GoogleFonts.dmSans(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text("$percent% ($status)",
                    style: GoogleFonts.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: statusColor)),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                LayoutBuilder(builder: (context, constraints) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    height: 12,
                    width: constraints.maxWidth * displayValue,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [statusColor.withOpacity(0.6), statusColor],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              advice,
              style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );
    });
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
              color: isSelected ? const Color(0xFF2E7D32) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[600],
                fontSize: 13,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildForecastContent(int index) {
    if (index == 0) return _buildDailyView();
    if (index == 1) return _buildDecadalView();
    return _buildSeasonalView();
  }

  
 Widget _buildDailyView() {
    return SizedBox(
      height: 130,
      child: Obx(() {
        if (controller.hourlyList.isEmpty) {
          return const Center(child: Text("Loading forecast..."));
        }
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: controller.hourlyList.length,
          itemBuilder: (context, index) {
            final item = controller.hourlyList[index];
            final isNow = index == 0;

            return GestureDetector(
              // --- NEW: ON TAP TRIGGER ---
              onTap: () => _showHourlyDetail(Get.context!, item),
              
              child: Container(
                width: 70,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isNow ? const Color(0xFF2E7D32) : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                      color: isNow ? Colors.transparent : Colors.grey.shade200),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.time,
                        style: TextStyle(
                            color: isNow ? Colors.white70 : Colors.grey,
                            fontSize: 12)),
                    
                    // Animated Icon
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: _getAnimatedIcon(
                          item.weatherCode, 
                          size: 40,
                          timeString: item.time
                      ),
                    ),
                    
                    Text(item.temp,
                        style: TextStyle(
                            color: isNow ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

 void _showHourlyDetail(BuildContext context, HourlyItem item) {
    // 1. Interpret Weather Code for Farmers
    String condition = "Clear";
    String advice = "Safe for most activities.";
    String sprayStatus = "Safe";
    Color statusColor = Colors.green;
    
    int code = item.weatherCode;

    if (code >= 95) {
      condition = "Thunderstorm";
      advice = "Seek shelter immediately. Do not stand near tall trees.";
      sprayStatus = "Unsafe";
      statusColor = Colors.red;
    } else if (code >= 60) {
      condition = "Rain";
      advice = "Soil will be wet. Avoid heavy machinery to prevent compaction.";
      sprayStatus = "Do Not Spray";
      statusColor = Colors.red;
    } else if (code >= 51) {
      condition = "Drizzle";
      advice = "Light moisture. Fertilizer application might be effective.";
      sprayStatus = "Risk of Washoff";
      statusColor = Colors.orange;
    } else if (code >= 3) {
      condition = "Cloudy";
      advice = "Good conditions for working in the field (low heat stress).";
      sprayStatus = "Optimal";
      statusColor = Colors.green;
    } else {
      condition = "Sunny";
      advice = "High evaporation. Ensure crops are irrigated if soil is dry.";
      sprayStatus = "Caution (Windy)"; 
      statusColor = Colors.green;
    }

    Get.bottomSheet(
      Container(
        width: double.infinity, // Ensure it takes full width
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        // --- FIX: WRAP IN SCROLL VIEW ---
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              // Handle Bar
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),

              // 1. Big Animated Icon
              SizedBox(
                height: 120,
                width: 120,
                child: _getAnimatedIcon(code, size: 120, timeString: item.time),
              ),
              
              // 2. Title & Temp
              Text(item.time == "Now" ? "Current Conditions" : "Forecast for ${item.time}", style: GoogleFonts.dmSans(color: Colors.grey)),
              const SizedBox(height: 4),
              Text("$condition  •  ${item.temp}", style: GoogleFonts.dmSans(fontSize: 28, fontWeight: FontWeight.bold)),
              
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              // 3. Farmer Action Grid
              Row(
                children: [
                  Expanded(
                    child: _detailBox(
                      "Spraying", 
                      sprayStatus, 
                      statusColor, 
                      PhosphorIcons.sprayBottle(PhosphorIconsStyle.fill)
                    )
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _detailBox(
                      "Field Work", 
                      code >= 60 ? "Muddy" : "Good", 
                      code >= 60 ? Colors.orange : Colors.green, 
                      PhosphorIcons.boot(PhosphorIconsStyle.fill)
                    )
                  ),
                ],
              ),
              
              const SizedBox(height: 24),

              // 4. Detailed Advice
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.3))
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        advice,
                        style: GoogleFonts.dmSans(fontSize: 14, color: Colors.blue[900], height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40), // Extra space at bottom
            ],
          ),
        ),
      ),
      // --- FIX: ALLOW TALLER SHEET ---
      isScrollControlled: true, 
    );
  }

  Widget _detailBox(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[700])),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }


  Widget _buildDecadalView() {
    return Obx(() {
      if (controller.tenDayRainChance.isEmpty) {
        return const SizedBox(
            height: 100, child: Center(child: CircularProgressIndicator()));
      }

      return Container(
        padding: const EdgeInsets.all(24),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER (Changed to Column to prevent overflow) ---
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("10-Day Rain Chance",
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text("Probability of precipitation",
                    style: GoogleFonts.dmSans(
                        color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 12), // Spacing before Legend
                
                // Legend (Now sits safely below title)
                Row(
                  children: [
                    _chartLegend(const Color(0xFFC62828), "High"),
                    const SizedBox(width: 12),
                    _chartLegend(const Color(0xFFFFB74D), "Med"),
                    const SizedBox(width: 12),
                    _chartLegend(const Color(0xFF4CAF50), "Low"),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 24),

            // --- CHART AREA (Y-Axis + Scrollable Bars) ---
            SizedBox(
              height: 180, // Total height
              child: Row(
                children: [
                  // 1. Y-AXIS (Fixed)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("100%", style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey)),
                      Text("75%", style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey[300])),
                      Text("50%", style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey)),
                      Text("25%", style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey[300])),
                      Text("0%", style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 20), // Spacing for date labels
                    ],
                  ),
                  const SizedBox(width: 12),
                  
                  // 2. BARS (Scrollable)
                  Expanded(
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: controller.tenDayRainChance.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        int chance = controller.tenDayRainChance[index];

                        // Date Label
                        DateTime date = DateTime.now().add(Duration(days: index));
                        String dateLabel = "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}";

                        // Colors
                        Color barColor;
                        if (chance > 70) {
                          barColor = const Color(0xFFC62828); // Red
                        } else if (chance > 40) {
                          barColor = const Color(0xFFFFB74D); // Yellow/Orange
                        } else {
                          barColor = const Color(0xFF4CAF50); // Green
                        }

                        // Height Calc (Max height available for bar is ~140 minus labels)
                        double maxBarHeight = 140;
                        double barHeight = (chance / 100) * maxBarHeight;
                        if(chance > 0 && barHeight < 4) barHeight = 4; // Min visibility

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Tooltip & Bar
                            Tooltip(
                              message: "$chance% Chance",
                              preferBelow: false,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: GoogleFonts.dmSans(
                                color: Colors.white, 
                                fontWeight: FontWeight.bold
                              ),
                              child: Column(
                                children: [
                                  // Label on top if high enough
                                  if (chance > 10)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(
                                        "$chance%",
                                        style: GoogleFonts.dmSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black54
                                        ),
                                      ),
                                    ),
                                  Container(
                                    width: 16,
                                    height: barHeight,
                                    decoration: BoxDecoration(
                                      color: barColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Date
                            Text(
                              dateLabel,
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                color: Colors.grey[600],
                                fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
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
    });
  }

  Widget _chartLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildSeasonalView() {
    return GestureDetector(
      onTap: () => _showSeasonalDetailSheet(Get.context!), // OPEN BOTTOM SHEET
      child: Obx(() => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(PhosphorIcons.plant(PhosphorIconsStyle.bold),
                        size: 32, color: Colors.green[700]),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20)
                      ),
                      child: Row(
                        children: [
                          Text("Tap for details", style: GoogleFonts.dmSans(fontSize: 10, color: Colors.green)),
                          const Icon(Icons.arrow_forward_ios, size: 10, color: Colors.green)
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Text(controller.currentSeasonTitle.value,
                    style: GoogleFonts.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900])),
                const SizedBox(height: 8),
                Text(
                  controller.currentSeasonMessage.value,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(color: Colors.green[800], height: 1.4),
                ),
                const SizedBox(height: 20),
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: controller.seasonProgress.value,
                    minHeight: 8,
                    backgroundColor: Colors.white,
                    color: Colors.green[600],
                  ),
                ),
              ],
            ),
          )),
    );
  }

  // --- THE NEW BOTTOM SHEET ---
  void _showSeasonalDetailSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: 600, // Tall sheet
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            
            // Header
            Text("Seasonal Outlook", style: GoogleFonts.dmSans(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() => Text(controller.seasonalOutlookMessage.value, style: GoogleFonts.dmSans(color: Colors.grey[600], fontSize: 14))),
            
            const SizedBox(height: 30),
            
            // 6-Month Chart
            Text("6-Month Rainfall Forecast", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            
            Expanded(
              child: Obx(() {
                if (controller.seasonalMonthList.isEmpty) return const Center(child: CircularProgressIndicator());
                
                // Find max rain for scaling
                double maxRain = controller.seasonalMonthList.map((m) => m['rain'] as double).reduce((a, b) => a > b ? a : b);
                if (maxRain == 0) maxRain = 1;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: controller.seasonalMonthList.map((data) {
                    double rain = data['rain'];
                    double heightPct = (rain / maxRain).clamp(0.1, 1.0); // Min 10% height
                    bool isWet = data['is_wet'];

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Tooltip / Value
                        Text("${rain.toInt()}", style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                        const SizedBox(height: 4),
                        
                        // Bar
                        Container(
                          width: 30, // Wider bars
                          height: 180 * heightPct, // Scale to available height
                          decoration: BoxDecoration(
                            color: isWet ? Colors.green[700] : Colors.orange[300],
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: isWet 
                                ? [Colors.green[900]!, Colors.green[400]!]
                                : [Colors.orange[400]!, Colors.orange[200]!]
                            )
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Month Label
                        Text(data['month'], style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    );
                  }).toList(),
                );
              }),
            ),
            
            const SizedBox(height: 30),
            
            // Key / Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendDot(Colors.green[700]!, "Wet (>100mm)"),
                const SizedBox(width: 20),
                _legendDot(Colors.orange[300]!, "Dry (<100mm)"),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      isScrollControlled: true, // Allows sheet to be taller
    );
  }
  
  Widget _legendDot(Color c, String t) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(t, style: GoogleFonts.dmSans(color: Colors.grey[700], fontSize: 12))
    ]);
  }

  
  // NOTE: Update _buildMiniCard to accept onTap
  Widget _buildMiniCard(String title, String value, IconData icon, Color color,
      String subtext, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 12),
              Text(title,
                  style: GoogleFonts.dmSans(
                      color: Colors.grey[600], fontSize: 12)),
              Text(value,
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87)),
              const SizedBox(height: 4),
              Text(subtext,
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: color, height: 1.2)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSprayingWindow() {
    return Obx(() {
      if (controller.sprayingForecast.isEmpty) {
        return const SizedBox.shrink();
      }

      bool isNowSafe = controller.isSprayingSafe.value;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Spraying Conditions",
                    style: GoogleFonts.dmSans(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: isNowSafe ? Colors.green.shade50 : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                      isNowSafe ? "Optimal Now" : "Unsafe Now",
                      style: TextStyle(
                          color: isNowSafe ? Colors.green[800] : Colors.red[800],
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.sprayingForecast.length,
                itemBuilder: (context, index) {
                  final item = controller.sprayingForecast[index];
                  bool isUnsafe = !item.isSafe;

                  IconData icon;
                  if (item.reason == "Rain") {
                    icon = PhosphorIcons.cloudRain();
                  } else if (item.reason == "Windy") {
                    icon = PhosphorIcons.wind();
                  } else {
                    icon = PhosphorIcons.drop();
                  }

                  return Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isUnsafe ? Colors.red.shade50 : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isUnsafe
                              ? Colors.red.shade100
                              : Colors.green.shade100),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(item.time,
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[700])),
                        const SizedBox(height: 4),
                        Icon(icon,
                            size: 20,
                            color: isUnsafe ? Colors.red : Colors.green),
                        const SizedBox(height: 4),
                        Text(item.reason,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isUnsafe ? Colors.red : Colors.green)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRainAccumulationCard() {
    return Obx(() {
      double past = double.tryParse(controller.pastWeekRain.value) ?? 0;
      double next = double.tryParse(controller.nextWeekRain.value) ?? 0;

      double maxValue = (past > next ? past : next);
      if (maxValue < 20) maxValue = 20;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.blue.shade50, shape: BoxShape.circle),
                      child: Icon(PhosphorIcons.drop(PhosphorIconsStyle.fill),
                          color: Colors.blue, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Text("Weekly Water Audit",
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                Text("mm", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Past 7 Days",
                          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          Container(
                              height: 10,
                              decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(5))),
                          FractionallySizedBox(
                            widthFactor: (past / maxValue).clamp(0.0, 1.0),
                            child: Container(
                                height: 10,
                                decoration: BoxDecoration(
                                    color: Colors.grey[500],
                                    borderRadius: BorderRadius.circular(5))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text("${past}mm",
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.grey[800])),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Container(width: 1, height: 40, color: Colors.grey[200]),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Next 7 Days",
                          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          Container(
                              height: 10,
                              decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(5))),
                          FractionallySizedBox(
                            widthFactor: (next / maxValue).clamp(0.0, 1.0),
                            child: Container(
                                height: 10,
                                decoration: BoxDecoration(
                                    color: Colors.blue,
                                    borderRadius: BorderRadius.circular(5))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text("${next}mm",
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue[800])),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: controller.waterBalanceColor.value.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: controller.waterBalanceColor.value.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: controller.waterBalanceColor.value),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      controller.waterBalanceMessage.value,
                      style: TextStyle(
                          color:
                              controller.waterBalanceColor.value.withOpacity(1.0),
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _buildSunlightCard() {
    return Obx(() => Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wb_twilight,
                            size: 18, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text("Daylight",
                            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(controller.daylightDuration.value,
                        style: GoogleFonts.dmSans(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("Sunrise: ${controller.sunriseTime.value}",
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(PhosphorIcons.cloudSun(),
                            size: 18, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text("Evaporation",
                            style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(controller.evaporationLevel.value,
                        style: GoogleFonts.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: controller.evaporationColor.value)),
                    const Text("Water loss from soil",
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),
            ),
          ],
        ));
  }



// ============================================================================
  // 🚀 BOTTOM SHEETS FOR DEEP DIVES
  // ============================================================================

  // 1. SOIL MOISTURE SHEET
  void _showSoilDetails(BuildContext context) {
    double moisture = controller.soilMoisture.value;
    int percent = (moisture * 100).round();
    
    _showStandardSheet(
      context: context,
      title: "Soil Moisture Analysis",
      icon: PhosphorIcons.drop(PhosphorIconsStyle.fill),
      iconColor: Colors.blue,
      content: Column(
        children: [
          _infoRow("Current Level", "$percent%", "Saturation Index"),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            "Understanding Your Soil",
            style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _bulletPoint("Below 20%: Wilting Point. Crops stop growing. Urgent irrigation needed."),
          _bulletPoint("20% - 45%: Optimal Range. Roots can easily absorb nutrients."),
          _bulletPoint("Above 45%: Saturation. Risk of root rot and nutrient leaching."),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
            child: Text("Based on this, check if your specific crop needs water today.", 
              style: GoogleFonts.dmSans(color: Colors.blue[900])),
          )
        ],
      ),
    );
  }

  // 2. SPRAYING SHEET
  void _showSprayingDetails(BuildContext context) {
    _showStandardSheet(
      context: context,
      title: "Spraying Window",
      icon: PhosphorIcons.sprayBottle(PhosphorIconsStyle.fill),
      iconColor: controller.isSprayingSafe.value ? Colors.green : Colors.red,
      content: Column(
        children: [
          Text("Next 6 Hours Forecast", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...controller.sprayingForecast.map((hour) {
            bool isSafe = hour.isSafe;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSafe ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(hour.time, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Text(hour.reason, style: TextStyle(color: isSafe ? Colors.green[800] : Colors.red[800])),
                      const SizedBox(width: 8),
                      Icon(
                        isSafe ? Icons.check_circle : Icons.cancel,
                        color: isSafe ? Colors.green : Colors.red,
                        size: 18,
                      )
                    ],
                  )
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(
            "Spraying Rule: Avoid spraying if Wind > 15km/h (Drift) or Rain Chance > 40% (Washoff).",
            style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  // 3. SUNLIGHT SHEET
  void _showSunlightDetails(BuildContext context) {
    _showStandardSheet(
      context: context,
      title: "Solar Cycle",
      icon: PhosphorIcons.sun(PhosphorIconsStyle.fill),
      iconColor: Colors.orange,
      content: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _sunDetail("Sunrise", controller.sunriseTime.value, Icons.wb_twilight),
              _sunDetail("Duration", controller.daylightDuration.value, Icons.timer),
              _sunDetail("Evaporation", controller.evaporationLevel.value, Icons.water_drop_outlined),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text("Photosynthesis Impact", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            "Sufficient daylight ensures good crop growth. High evaporation rates mean you lose soil water faster,  consider mulching to retain moisture.",
            style: GoogleFonts.dmSans(color: Colors.grey[700], height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // 4. RAIN AUDIT SHEET 
   // 4. RAIN AUDIT SHEET (Dynamic Advice Version)
  void _showRainAuditDetails(BuildContext context) {
    // 1. Get Values
    double past = double.tryParse(controller.pastWeekRain.value) ?? 0;
    double next = double.tryParse(controller.nextWeekRain.value) ?? 0;
    
    // 2. Determine Specific Advice
    String adviceTitle = "";
    String adviceBody = "";
    Color adviceColor = Colors.blue;
    IconData adviceIcon = Icons.info;

    if (past < 10 && next < 10) {
      // SCENARIO: DROUGHT RISK
      adviceTitle = "CRITICAL: Irrigate Now";
      adviceBody = "Your field received almost no rain last week (${past}mm), and the forecast shows no help coming (${next}mm). Your crops are likely water-stressed. Start your pumps immediately.";
      adviceColor = Colors.red;
      adviceIcon = Icons.water_drop;
    } else if (past > 50 && next > 50) {
      // SCENARIO: FLOOD RISK
      adviceTitle = "ACTION: Flood Prevention";
      adviceBody = "Your soil is likely saturated from last week's rain (${past}mm), and more heavy rain is coming (${next}mm). Stop all irrigation. Clear drainage channels now to prevent root rot.";
      adviceColor = Colors.orange;
      adviceIcon = Icons.warning_amber;
    } else if (past < 15 && next > 40) {
      // SCENARIO: RELIEF COMING
      adviceTitle = "Wait for the Rain";
      adviceBody = "It has been dry recently, but help is on the way! Heavy rain is forecasted for the coming week (${next}mm). You can likely save money by delaying irrigation for 24-48 hours.";
      adviceColor = Colors.blue;
      adviceIcon = Icons.cloud_download;
    } else if (past > 40 && next < 10) {
      // SCENARIO: RETENTION
      adviceTitle = "Conserve Moisture";
      adviceBody = "You had good rain last week, but the coming week looks dry. If you have mulch, apply it now to trap the moisture currently in the soil.";
      adviceColor = Colors.green;
      adviceIcon = Icons.grass;
    } else {
      // SCENARIO: NORMAL
      adviceTitle = "Conditions are Stable";
      adviceBody = "Your water balance is healthy. Rainfall is consistent. Continue with your standard monitoring routine.";
      adviceColor = Colors.blue;
      adviceIcon = Icons.thumb_up;
    }

    _showStandardSheet(
      context: context,
      title: "Weekly Water Audit",
      icon: PhosphorIcons.cloudRain(PhosphorIconsStyle.fill),
      iconColor: Colors.blue[800]!,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. The Data Visuals
          Row(
            children: [
              Expanded(child: _auditBox("Last 7 Days\n(Received)", "${controller.pastWeekRain} mm", Colors.grey)),
              const SizedBox(width: 12),
              Expanded(child: _auditBox("Next 7 Days\n(Forecast)", "${controller.nextWeekRain} mm", Colors.blue)),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // 2. DYNAMIC ADVICE CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: adviceColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: adviceColor.withOpacity(0.5))
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(adviceIcon, color: adviceColor),
                    const SizedBox(width: 12),
                    Text(adviceTitle, 
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16, color: adviceColor)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  adviceBody,
                  style: GoogleFonts.dmSans(fontSize: 14, color: Colors.black87, height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // 3. Pro Tip (Static Helper)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb, size: 20, color: Colors.orange[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Smart Farmer Tip: Always check this audit before applying fertilizer. If 'Next 7 Days' shows heavy rain, wait, otherwise, your expensive fertilizer will just wash away!",
                  style: GoogleFonts.dmSans(color: Colors.grey[700], fontSize: 13, height: 1.4, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // 5. DRYING SHEET
  void _showDryingDetails(BuildContext context) {
    _showStandardSheet(
      context: context,
      title: "Crop Drying Index",
      icon: PhosphorIcons.sunDim(PhosphorIconsStyle.fill),
      iconColor: Colors.orange,
      content: Column(
        children: [
          _infoRow("Current Humidity", "${controller.humidity.value}%", "Moisture in air"),
          _infoRow("Wind Speed", "${controller.windSpeed.value} km/h", "Airflow"),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            "Low humidity (<50%) and high wind speed accelerate drying (e.g., Cocoa, Maize). High humidity increases risk of mold.",
            style: GoogleFonts.dmSans(color: Colors.grey[700], height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // 6. PEST SHEET
  void _showPestDetails(BuildContext context) {
    _showStandardSheet(
      context: context,
      title: "Pest & Disease Risk",
      icon: PhosphorIcons.bug(PhosphorIconsStyle.fill),
      iconColor: controller.pestColor.value,
      content: Column(
        children: [
          _infoRow("Risk Level", controller.pestRisk.value, "Current Status"),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            "High humidity (>85%) combined with high temperatures creates perfect conditions for fungal diseases like Black Pod (Cocoa) or Blights (Tomatoes).",
            style: GoogleFonts.dmSans(color: Colors.grey[700], height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // 7. MAIN WEATHER SHEET
  void _showMainWeatherDetails(BuildContext context) {
    _showStandardSheet(
      context: context,
      title: "Current Conditions",
      icon: PhosphorIcons.cloudSun(PhosphorIconsStyle.fill),
      iconColor: Colors.blue,
      content: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _weatherGridItem("Humidity", "${controller.humidity.value}%", PhosphorIcons.drop()),
              _weatherGridItem("Wind", "${controller.windSpeed.value} km/h", PhosphorIcons.wind()),
              _weatherGridItem("Rain Chance", "${controller.rainChance.value}%", PhosphorIcons.umbrella()),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            "This data is real-time from the nearest weather station. Use it to plan your immediate activities for the next 2-3 hours.",
            style: GoogleFonts.dmSans(color: Colors.grey[700], height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


// --- HELPER WIDGETS ---

  void _showStandardSheet({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color iconColor,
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
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Icon(icon, size: 48, color: iconColor),
              const SizedBox(height: 12),
              Text(title, style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.bold)),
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

  Widget _infoRow(String label, String value, String sub) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(sub, style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 12)),
            ],
          ),
          Text(value, style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[800])),
        ],
      ),
    );
  }

  Widget _bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6.0),
            child: Icon(Icons.circle, size: 6, color: Colors.grey),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.dmSans(color: Colors.grey[800], height: 1.4))),
        ],
      ),
    );
  }

  Widget _sunDetail(String label, String val, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.orange, size: 24),
        const SizedBox(height: 8),
        Text(val, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _auditBox(String label, String val, Color c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(val, style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold, color: c)),
          const SizedBox(height: 4),
          Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _weatherGridItem(String label, String val, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.blue),
        ),
        const SizedBox(height: 8),
        Text(val, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}








