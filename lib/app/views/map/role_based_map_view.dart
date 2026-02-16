import 'dart:ui'; 
import 'package:ai_wds_ghana/app/controllers/map_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class RoleBasedMapView extends StatelessWidget {
  const RoleBasedMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MapboxController());
    
    final accentColor = controller.userRole.value == "fisherfolk" 
        ? const Color(0xFF1565C0) 
        : const Color(0xFF2E7D32); 

    return Scaffold(
      extendBodyBehindAppBar: true, 
      body: Stack(
        children: [
          // 1. FULL SCREEN MAP
          Obx(() => MapWidget(
            onMapCreated: controller.onMapCreated,
            cameraOptions: CameraOptions(
              center: Point(coordinates: Position(-1.0, 7.0)), 
              zoom: 6.2,
            ),
           styleUri: controller.userRole.value == "farmer"
                ? MapboxStyles.SATELLITE_STREETS
                : MapboxStyles.DARK, 
            onTapListener: (MapContentGestureContext context) async {
              controller.onMapTapped(context.touchPosition);
            },
          )),

          // 2. HEADER
          Positioned(
            top: 60, left: 20, right: 20,
            child: _buildGlassHeader(accentColor, controller),
          ),

          // 3. WEATHER INFO
          Positioned(
            top: 130, left: 0, right: 0,
            child: _buildWeatherInfoCard(controller),
          ),
          

            // 4. DYNAMIC LEGEND (Role Based) & TIMELINE CONTROLS
          Positioned(
            bottom: 0, left: 20, right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildFloatingButtons(controller, accentColor),
                const SizedBox(height: 16), 
                controller.userRole.value == "farmer" ? _buildFarmerLegend(controller): SizedBox.shrink(),
               controller.userRole.value == "fisherfolk" ? _buildFisherLegend(controller) : SizedBox.shrink(),
                 controller.userRole.value == "public" ? _buildPublicLegend(controller): SizedBox.shrink(),
                 const SizedBox(height: 12),
                _buildTimelineControl(controller, accentColor),
                 const SizedBox(height: 12),
                   _buildCompactLegend(controller),
                 const SizedBox(height: 12),
              ],
            ),
          ),
          
         
        ],
      ),
    );
  }

  Widget _buildPublicLegend(MapboxController controller) {
    return Obx(() {
      return Container(
        // Constrain height if the list gets too long on small screens
        constraints: const BoxConstraints(maxHeight: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E).withOpacity(0.9), 
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)]
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.public, color: Colors.grey, size: 14),
                  const SizedBox(width: 6),
                  Text("NATIONAL RISK MONITOR", style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ],
              ),
              const SizedBox(height: 12),

              // --- NORTHERN SECTOR ---
              Text("NORTHERN SECTOR", style: GoogleFonts.dmSans(color: Colors.grey[600], fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              _zoneStatusRow("Tamale", controller.tamaleColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Wa", controller.waColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Bolgatanga", controller.bolgaColor.value, isPublic: true),
              
              const SizedBox(height: 12),

              // --- MIDDLE SECTOR ---
              Text("MIDDLE SECTOR", style: GoogleFonts.dmSans(color: Colors.grey[600], fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              _zoneStatusRow("Kumasi", controller.kumasiColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Sunyani", controller.sunyaniColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Koforidua", controller.kofColor.value, isPublic: true),

              const SizedBox(height: 12),

              // --- SOUTHERN SECTOR ---
              Text("SOUTHERN SECTOR", style: GoogleFonts.dmSans(color: Colors.grey[600], fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              _zoneStatusRow("Accra", controller.accraColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Takoradi", controller.tadiColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Cape Coast", controller.capeColor.value, isPublic: true),
              const SizedBox(height: 4),
              _zoneStatusRow("Ho", controller.hoColor.value, isPublic: true),
            ],
          ),
        ),
      );
    });
  }

  // --- FARMER LEGEND ---
  Widget _buildFarmerLegend(MapboxController controller) {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("SOIL MOISTURE INDEX", style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("Local: ${controller.currentSoilLevel.value}", style: GoogleFonts.dmSans(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 8),
            _zoneStatusRow("Northern Belt", controller.northSoilColor.value),
            const SizedBox(height: 6),
            _zoneStatusRow("Middle Belt", controller.middleSoilColor.value),
            const SizedBox(height: 6),
            _zoneStatusRow("Southern Belt", controller.southSoilColor.value),
          ],
        ),
      );
    });
  }

  // --- FISHER LEGEND ---
  Widget _buildFisherLegend(MapboxController controller) {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("NATIONAL COASTAL WATCH", style: GoogleFonts.dmSans(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("You are in: ${controller.currentZoneName.value}", style: GoogleFonts.dmSans(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 8),
            _zoneStatusRow("West Zone", controller.westColor.value),
            const SizedBox(height: 6),
            _zoneStatusRow("Central Zone", controller.centralColor.value),
            const SizedBox(height: 6),
            _zoneStatusRow("East Zone", controller.eastColor.value),
            const SizedBox(height: 8),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 8),
             Row(children: [
              const Icon(Icons.circle, color: Colors.yellow, size: 8),
              const SizedBox(width: 6),
              Text("Your Virtual Buoy", style: GoogleFonts.dmSans(color: Colors.white, fontSize: 10)),
            ]),
          ],
        ),
      );
    });
  }

 Widget _zoneStatusRow(String label, Color color, {bool isPublic = false}) {
    String statusText = "Safe";
   
   // Standard Logic
    if (color == Colors.green) statusText = "SAFE / GOOD";
    if (color.value == 0xFF9E9E9E) statusText = "Syncing..."; 

    // Public Specific Logic (Urban Risks)
    if (isPublic) {
      if (color == Colors.red) statusText = "FLOOD RISK";
      if (color == Colors.orange) statusText = "HEAT STRESS";
      if (color == Colors.blue) statusText = "RAINY";
      if (color == Colors.green) statusText = "CLEAR";
    } else {
      // Farmer/Fisher Logic
      if (color == Colors.red) statusText = "DANGER / DRY";
      if (color == Colors.orange) statusText = "CAUTION / LOW";
      if (color == Colors.blue) statusText = "SATURATED";
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 11)),
          ],
        ),
        const SizedBox(width: 12),
        Text(statusText, style: GoogleFonts.dmSans(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

   
  
  Widget _buildWeatherInfoCard(MapboxController controller) {
    return Obx(() {
      if (controller.selectedWeatherInfo.value.isEmpty) return const SizedBox.shrink();
      final cardColor = controller.selectedWeatherColor.value;
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: cardColor.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 4))]),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.water_drop, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(controller.selectedWeatherInfo.value, style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(width: 12),
              GestureDetector(onTap: () => controller.selectedWeatherInfo.value = "", child: const Icon(Icons.close, color: Colors.white70, size: 18)),
            ],
          ),
        ),
      );
    });
  }
   
  Widget _buildGlassHeader(Color accentColor, MapboxController controller) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Obx(() {
          final isDanger = controller.warningLevel.value >= 3;
          final isWarning = controller.warningLevel.value == 2;
      String title = "Live Satellite";
          if (controller.userRole.value == "farmer") title = "Agri-Monitor";
          if (controller.userRole.value == "fisherfolk") title = "Marine Radar";
          if (controller.userRole.value == "public") title = "Urban Watch"; // New Title

          Color bgColor = Colors.white.withOpacity(0.85);
          Color textColor = Colors.black87;

          IconData iconData = controller.userRole.value == "fisherfolk" ? PhosphorIcons.boat(PhosphorIconsStyle.fill) : PhosphorIcons.globeHemisphereWest(PhosphorIconsStyle.fill);
          String status = controller.isFrameLoading.value ? "Syncing..." : "Live Connection";

          if (isDanger) {
            bgColor = const Color(0xFFD32F2F).withOpacity(0.9); textColor = Colors.white; iconData = PhosphorIcons.warning(PhosphorIconsStyle.fill); title = "STORM ALERT"; status = "${controller.warningMessage.value} nearby";
          } else if (isWarning) {
            bgColor = const Color(0xFFFB8C00).withOpacity(0.9); textColor = Colors.white; title = "Heavy Rain"; status = "Approaching location";
          } 
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.5))),
            child: Row(children: [
                Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: isDanger || isWarning ? Colors.white.withOpacity(0.2) : accentColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(iconData, color: isDanger || isWarning ? Colors.white : accentColor, size: 20)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)), Text(status, style: GoogleFonts.dmSans(fontSize: 11, color: isDanger ? Colors.white70 : Colors.grey[700]))]),
                const Spacer(),
                controller.isFrameLoading.value 
                  ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: isDanger || isWarning ? Colors.white : accentColor))
                  : Icon(Icons.check_circle, color: isDanger || isWarning ? Colors.white : accentColor, size: 16),
              ]),
          );
        }),
      ),
    );
  }
  
  Widget _buildTimelineControl(MapboxController controller, Color accentColor) {
    return Obx(() {
      if (!controller.showWeatherLayer.value){ return const SizedBox.shrink();}
      double current = controller.currentForecastMin.value.toDouble();
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.8), borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(current == 0 ? "LIVE NOW" : "+${current.toInt()} MIN FORECAST", style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold)), Text(current == 0 ? "Observed" : "Prediction", style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 12))]),
                const SizedBox(height: 8),
                Row(children: [GestureDetector(onTap: controller.togglePlayback, child: Icon(controller.isPlaying.value ? Icons.pause : Icons.play_arrow, color: Colors.white)), Expanded(child: SliderTheme(data: SliderThemeData(trackHeight: 2, activeTrackColor: accentColor, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6), overlayShape: const RoundSliderOverlayShape(overlayRadius: 14)), child: Slider(value: current, min: 0, max: 120, divisions: 8, onChanged: (val) { int step = (val / 15).round() * 15; controller.updateMapTime(step); })))])
              ]),
          ),
        ),
      );
    });
  }

  Widget _buildFloatingButtons(MapboxController controller, Color defaultAccent) {
    return Obx(() {
      Color roleColor;
      switch (controller.userRole.value) {
        case "farmer": roleColor = const Color(0xFF2E7D32); break;
        case "fisherfolk": roleColor = const Color(0xFF1565C0); break;
        default: roleColor = const Color(0xFFE65100);
      }

      return Column(children: [
          FloatingActionButton.small(heroTag: "layers", onPressed: controller.toggleLayerVisibility, backgroundColor: Colors.white, child: const Icon(Icons.layers, color: Colors.black)),
          const SizedBox(height: 12),
          FloatingActionButton.small(heroTag: "loc", onPressed: controller.flyToUserLocation, backgroundColor: roleColor, child: const Icon(Icons.my_location, color: Colors.white)),
        ]);
    });
  }
  

  Widget _buildCompactLegend(MapboxController controller) {
     if (controller.showWeatherLayer.value == false ) {
      return const SizedBox.shrink();
      }else{
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Rainfall Intensity:", style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.bold)),
            _legendDot(const Color(0xFF2579d4), "Light"),
            const SizedBox(width: 8),
            _legendDot(const Color(0xFF32CD32), "Mod"),
            const SizedBox(width: 8),
            _legendDot(const Color(0xFFFB8349), "Storm"),
          ],
        ),
      );
    }
  }

  Widget _legendDot(Color color, String label) {
    return Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 4), Text(label, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.bold))]);
  }
}