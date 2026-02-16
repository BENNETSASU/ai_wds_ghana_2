import 'dart:async';
import 'dart:convert';
import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart';
import 'package:ai_wds_ghana/app/views/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:http/http.dart' as http;

class MapboxController extends GetxController {
  MapboxMap? mapboxMap;
  
  CircleAnnotationManager? _circleManager;
  PolygonAnnotationManager? _polygonManager; 

  late HomeController _homeController; 
  // Cache for Farmer Data to handle the race condition
  List<dynamic>? _cachedFarmerData;
  // --- UI State ---
  var isFrameLoading = false.obs;
  var isPlaying = false.obs;
  var showWeatherLayer = true.obs;
  var currentForecastMin = 0.obs;

  // --- PUBLIC URBAN RISK STATE (Public) ---
  var accraColor = const Color(0xFF9E9E9E).obs;
  var kumasiColor = const Color(0xFF9E9E9E).obs;
  var tamaleColor = const Color(0xFF9E9E9E).obs;
  var tadiColor = const Color(0xFF9E9E9E).obs;

  // --- NEW: Add the missing Regional Capitals ---
  var capeColor = const Color(0xFF9E9E9E).obs;
  var hoColor = const Color(0xFF9E9E9E).obs;
  var sunyaniColor = const Color(0xFF9E9E9E).obs;
  var kofColor = const Color(0xFF9E9E9E).obs;
  var waColor = const Color(0xFF9E9E9E).obs;
  var bolgaColor = const Color(0xFF9E9E9E).obs;

  // --- MARINE SAFETY STATE (Fisher) ---
  var westColor = const Color(0xFF9E9E9E).obs; // Default Grey
  var centralColor = const Color(0xFF9E9E9E).obs;
  var eastColor = const Color(0xFF9E9E9E).obs;
  var currentZoneName = "Scanning...".obs; 

  // --- FARMER SOIL STATE (Farmer) ---
  var northSoilColor = const Color(0xFF9E9E9E).obs;
  var middleSoilColor = const Color(0xFF9E9E9E).obs;
  var southSoilColor = const Color(0xFF9E9E9E).obs;
  var currentSoilLevel = "Unknown".obs; 

  // --- USER ROLE STATE ---
  var userRole = "public".obs; 

  var selectedWeatherInfo = "".obs;
  var selectedWeatherColor = const Color(0xFF1976D2).obs; 
  var warningMessage = "".obs; 
  var warningLevel = 0.obs;    
  
  geo.Position? userLastKnownPosition; 
  geo.Position? nearestCoastalPoint; 

  final String baseUrl = "https://dev.fastaweather.com/api/v1/vts";
  final String token = fasta_weather_token; 
  Timer? _playbackTimer;

  // --- PUBLIC URBAN RISK STATE (Aggregated by Sector) ---
  var northSectorColor = const Color(0xFF9E9E9E).obs;
  var middleSectorColor = const Color(0xFF9E9E9E).obs;
  var southSectorColor = const Color(0xFF9E9E9E).obs;

// --- 🏙️ PUBLIC ZONES (Expanded National Coverage) ---
  // SOUTH (Accra, Takoradi, Cape Coast, Ho)
  final List<List<double>> _accraPoly = [[-0.35, 5.75], [-0.05, 5.75], [-0.05, 5.50], [-0.35, 5.50], [-0.35, 5.75]];
  final List<List<double>> _tadiPoly = [[-1.85, 5.00], [-1.65, 5.00], [-1.65, 4.80], [-1.85, 4.80], [-1.85, 5.00]];
  final List<List<double>> _capePoly = [[-1.35, 5.20], [-1.15, 5.20], [-1.15, 5.00], [-1.35, 5.00], [-1.35, 5.20]]; // Cape Coast
  final List<List<double>> _hoPoly = [[0.35, 6.70], [0.55, 6.70], [0.55, 6.50], [0.35, 6.50], [0.35, 6.70]];       // Ho

  // MIDDLE (Kumasi, Sunyani, Koforidua)
  final List<List<double>> _kumasiPoly = [[-1.75, 6.80], [-1.45, 6.80], [-1.45, 6.50], [-1.75, 6.50], [-1.75, 6.80]];
  final List<List<double>> _sunyaniPoly = [[-2.45, 7.45], [-2.20, 7.45], [-2.20, 7.20], [-2.45, 7.20], [-2.45, 7.45]]; // Sunyani
  final List<List<double>> _kofPoly = [[-0.40, 6.20], [-0.15, 6.20], [-0.15, 6.00], [-0.40, 6.00], [-0.40, 6.20]];     // Koforidua

  // NORTH (Tamale, Wa, Bolgatanga)
  final List<List<double>> _tamalePoly = [[-0.95, 9.55], [-0.70, 9.55], [-0.70, 9.30], [-0.95, 9.30], [-0.95, 9.55]];
  final List<List<double>> _waPoly = [[-2.60, 10.15], [-2.40, 10.15], [-2.40, 9.95], [-2.60, 9.95], [-2.60, 10.15]];   // Wa
  final List<List<double>> _bolgaPoly = [[-0.95, 10.90], [-0.75, 10.90], [-0.75, 10.70], [-0.95, 10.70], [-0.95, 10.90]]; // Bolgatanga



  // --- 🌊 FISHER ZONES (Marine) ---
  final List<List<double>> _westZonePoly = [
    [-3.10, 5.11], [-1.75, 4.88], [-1.75, 3.50], [-3.10, 3.50], [-3.10, 5.11]
  ];
  final List<List<double>> _centralZonePoly = [
    [-1.75, 4.88], [0.00, 5.65], [0.00, 3.50], [-1.75, 3.50], [-1.75, 4.88]
  ];
  final List<List<double>> _eastZonePoly = [
    [0.00, 5.65], [1.10, 6.10], [1.10, 3.50], [0.00, 3.50], [0.00, 5.65]
  ];

  // --- 🚜 FARMER ZONES (Land) ---
  final List<List<double>> _northFarmPoly = [
    [-2.8, 11.2], [0.5, 11.2], [0.5, 8.0], [-2.8, 8.0], [-2.8, 11.2]
  ];
  final List<List<double>> _middleFarmPoly = [
    [-3.0, 8.0], [0.8, 8.0], [0.8, 6.5], [-3.0, 6.5], [-3.0, 8.0]
  ];
  final List<List<double>> _southFarmPoly = [
    [-3.2, 6.5], [1.1, 6.5], [1.1, 4.8], [-3.2, 4.8], [-3.2, 6.5]
  ];

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<HomeController>()) {
      _homeController = Get.find<HomeController>();
      ever(_homeController.marineWaveHeight, (_) => _refreshFishermanUI());
      ever(_homeController.isRedFlag, (_) => _refreshFishermanUI());
    }
    try {
      if (Get.isRegistered<AuthService>()) {
        final authService = Get.find<AuthService>();
        if (authService.currentRole.value.isNotEmpty) {
           userRole.value = authService.currentRole.value;
        }
      }
    } catch (e) {
      debugPrint("⚠️ Defaulting to public");
    }
  }


void _attemptUpdateSoilText() {
    // We need BOTH location and data to calculate the local index
    if (userLastKnownPosition != null && _cachedFarmerData != null) {
      double lat = userLastKnownPosition!.latitude;
      
      if (lat > 8.0) {
        _updateSoilStatusText(_cachedFarmerData![0]);
      } else if (lat > 6.5) {
        _updateSoilStatusText(_cachedFarmerData![1]);
      } else {
        _updateSoilStatusText(_cachedFarmerData![2]);
      }
    }
  }
  void onMapCreated(MapboxMap map) async {
    this.mapboxMap = map;
    _circleManager = await map.annotations.createCircleAnnotationManager();
    _polygonManager = await map.annotations.createPolygonAnnotationManager();
    
    // Initial Draw based on Role
    if (userRole.value == 'fisherfolk') {
      _fetchAndDrawMarineZones();
    } else if (userRole.value == 'farmer') {
      _fetchAndDrawFarmerZones();
    }else{
      _fetchAndDrawPublicZones();
    }

    await _initializeLocation();
    _loadWeatherLayers();
  }

 // =========================================================
  // 🏙️ PUBLIC URBAN ZONES (National Scan)
  // =========================================================

  Future<void> _fetchAndDrawPublicZones() async {
    showWeatherLayer.value = true;

    try {
      // 1. Coordinates for 10 Cities
      // Accra, Tadi, Cape, Ho (South) | Kumasi, Sunyani, Koforidua (Middle) | Tamale, Wa, Bolga (North)
      String lats = "5.60,4.90,5.10,6.60,6.68,7.33,6.09,9.40,10.06,10.78";
      String lngs = "-0.18,-1.77,-1.25,0.47,-1.62,-2.32,-0.26,-0.84,-2.50,-0.85";
      
      final url = Uri.parse(
        "https://api.open-meteo.com/v1/forecast?latitude=$lats&longitude=$lngs&current=temperature_2m,precipitation,weather_code&timezone=auto"
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);
        
       // 2. Determine Colors
        Color cAccra = _determinePublicRiskColor(results[0]);
        Color cTadi = _determinePublicRiskColor(results[1]);
        Color cCape = _determinePublicRiskColor(results[2]);
        Color cHo = _determinePublicRiskColor(results[3]);
        
        Color cKumasi = _determinePublicRiskColor(results[4]);
        Color cSunyani = _determinePublicRiskColor(results[5]);
        Color cKof = _determinePublicRiskColor(results[6]);

        Color cTamale = _determinePublicRiskColor(results[7]);
        Color cWa = _determinePublicRiskColor(results[8]);
        Color cBolga = _determinePublicRiskColor(results[9]);

        // --- UPDATE STATE VARIABLES ---
        accraColor.value = cAccra;
        tadiColor.value = cTadi;
        capeColor.value = cCape;
        hoColor.value = cHo;
        
        kumasiColor.value = cKumasi;
        sunyaniColor.value = cSunyani;
        kofColor.value = cKof;
        
        tamaleColor.value = cTamale;
        waColor.value = cWa;
        bolgaColor.value = cBolga;

        // 4. Draw All Polygons on Map
        await _drawPublicPolygons(
          [cAccra, cTadi, cCape, cHo], 
          [cKumasi, cSunyani, cKof], 
          [cTamale, cWa, cBolga]
        );
      }
    } catch (e) {
      print("❌ Public Zone Error: $e");
    }
  }

  Color _determinePublicRiskColor(dynamic data) {
    // Logic: Red = Flood/Storm, Orange = Heat, Green = Safe, Blue = Rain
    double rain = (data['current']['precipitation'] ?? 0.0) as double;
    double temp = (data['current']['temperature_2m'] ?? 0.0) as double;
    
    if (rain > 5.0) return Colors.red; // Flood Risk
    if (temp > 34.0) return Colors.orange; // Heat Stress
    if (rain > 0.5) return Colors.blue; // Just Raining
    return Colors.green; // Clear/Safe
  }

// Helper to find the "Most Dangerous" color for the sector summary
  Color _getWorstColor(List<Color> colors) {
    if (colors.contains(Colors.red)) return Colors.red;
    if (colors.contains(Colors.orange)) return Colors.orange;
    if (colors.contains(Colors.blue)) return Colors.blue;
    return Colors.green;
  }
 
 
 Future<void> _drawPublicPolygons(List<Color> southColors, List<Color> middleColors, List<Color> northColors) async {
    if (_polygonManager == null) return;
    await _polygonManager?.deleteAll();
    
    // South
    await _drawZone(_accraPoly, southColors[0]);
    await _drawZone(_tadiPoly, southColors[1]);
    await _drawZone(_capePoly, southColors[2]);
    await _drawZone(_hoPoly, southColors[3]);

    // Middle
    await _drawZone(_kumasiPoly, middleColors[0]);
    await _drawZone(_sunyaniPoly, middleColors[1]);
    await _drawZone(_kofPoly, middleColors[2]);

    // North
    await _drawZone(_tamalePoly, northColors[0]);
    await _drawZone(_waPoly, northColors[1]);
    await _drawZone(_bolgaPoly, northColors[2]);
  }

  // =========================================================
  // 🚜 FARMER LOGIC
  // =========================================================

  Future<void> _fetchAndDrawFarmerZones() async {
    // Force Weather Layer OFF for Farmer
     showWeatherLayer.value = false;

    try {
      String lats = "9.40,7.00,5.55";
      String lngs = "-0.80,-1.50,-0.20";
      
      final url = Uri.parse(
        "https://api.open-meteo.com/v1/forecast?latitude=$lats&longitude=$lngs&hourly=soil_moisture_0_to_1cm&timezone=auto"
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);
        
        Color cNorth = _determineSoilColor(results[0]);
        Color cMiddle = _determineSoilColor(results[1]);
        Color cSouth = _determineSoilColor(results[2]);

        northSoilColor.value = cNorth;
        middleSoilColor.value = cMiddle;
        southSoilColor.value = cSouth;

        await _drawFarmerPolygons(cNorth, cMiddle, cSouth);
        
        // 2. TRY TO UPDATE TEXT (Will work if location is already ready)
        _attemptUpdateSoilText();
      }
    } catch (e) {
      print("❌ Farmer Zone Error: $e");
    }
  }

  Color _determineSoilColor(dynamic data) {
    var hourly = data['hourly']['soil_moisture_0_to_1cm'] ?? [];
    double moisture = hourly.isNotEmpty ? (hourly[0] as num).toDouble() : 0.0;
    
    if (moisture < 0.15) return Colors.red;    
    if (moisture < 0.25) return Colors.orange; 
    if (moisture < 0.40) return Colors.green;  
    return Colors.blue;                        
  }

  void _updateSoilStatusText(dynamic data) {
    var hourly = data['hourly']['soil_moisture_0_to_1cm'] ?? [];
    double moisture = hourly.isNotEmpty ? (hourly[0] as num).toDouble() : 0.0;

debugPrint("moistureee:  $moisture");

    currentSoilLevel.value = "${(moisture * 100).toStringAsFixed(0)}% Moisture";
  }

  Future<void> _drawFarmerPolygons(Color cNorth, Color cMiddle, Color cSouth) async {
    if (_polygonManager == null) return;
    await _polygonManager?.deleteAll();
    await _drawZone(_northFarmPoly, cNorth);
    await _drawZone(_middleFarmPoly, cMiddle);
    await _drawZone(_southFarmPoly, cSouth);
  }

  // =========================================================
  // 🌊 FISHER LOGIC
  // =========================================================

  void _refreshFishermanUI() {
    if (userRole.value == 'fisherfolk') {
      _fetchAndDrawMarineZones();
    }
  }

  Future<void> _fetchAndDrawMarineZones() async {
    // FIX: Ensure timeline is not visible!
    showWeatherLayer.value = false;

    try {
      String lats = "4.85,4.95,5.60";
      String lngs = "-2.50,-1.00,0.80";
      
      final url = Uri.parse(
        "https://marine-api.open-meteo.com/v1/marine?latitude=$lats&longitude=$lngs&current=wave_height,wind_speed_10m&timezone=auto"
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);
        
        Color cWest = _determineMarineColor(results[0]);
        Color cCentral = _determineMarineColor(results[1]);
        Color cEast = _determineMarineColor(results[2]);

        westColor.value = cWest;
        centralColor.value = cCentral;
        eastColor.value = cEast;

        _drawMarinePolygons(cWest, cCentral, cEast);
      }
    } catch (e) { print("❌ Marine Zone Error: $e"); }
  }

  Color _determineMarineColor(dynamic data) {
    double wave = (data['current']['wave_height'] ?? 0.0) as double;
    double wind = (data['current']['wind_speed_10m'] ?? 0.0) as double;
    
    if (wave > 2.2 || wind > 25) return Colors.red;
    if (wave > 1.6 || wind > 15) return Colors.orange;
    return Colors.green;
  }

  Future<void> _drawMarinePolygons(Color cWest, Color cCentral, Color cEast) async {
    if (_polygonManager == null) return;
    await _polygonManager?.deleteAll();
    await _drawZone(_westZonePoly, cWest);
    await _drawZone(_centralZonePoly, cCentral);
    await _drawZone(_eastZonePoly, cEast);
  }

  Future<void> _drawZone(List<List<double>> coordinates, Color color) async {
    List<Position> positions = coordinates.map((c) => Position(c[0], c[1])).toList();
    await _polygonManager?.create(PolygonAnnotationOptions(
      geometry: Polygon(coordinates: [positions]),
      fillColor: color.withOpacity(0.3).value, 
      fillOutlineColor: color.value,
      fillSortKey: 1, 
    ));
  }

  // =========================================================
  // 📍 INITIALIZATION
  // =========================================================

  Future<void> _initializeLocation() async {
    try {
      // 1. Check Service Status
      bool serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // FEEDBACK: Update Zone Text so it doesn't say "Scanning..."
        currentZoneName.value = "GPS Off";
        
        Get.snackbar(
          "Location Disabled", 
          "Turn on GPS to see your active zone.", 
          backgroundColor: Colors.redAccent, 
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () => geo.Geolocator.openLocationSettings(),
            child: const Text("TURN ON", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          )
        );
        return;
      }

      // 2. Check Permissions
      var permission = await geo.Geolocator.checkPermission();
      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
        if (permission == geo.LocationPermission.denied) {
          currentZoneName.value = "Permission Denied";
          return;
        }
      }
      if (permission == geo.LocationPermission.deniedForever) {
        currentZoneName.value = "Permission Blocked";
        return;
      }

      // 3. Get Position
      geo.Position p = await geo.Geolocator.getCurrentPosition();
      userLastKnownPosition = p; 

      if (userRole.value == 'fisherfolk') {
        // --- FISHER SETUP ---
        double coastLat = _getCoastLatitude(p.longitude);
        nearestCoastalPoint = geo.Position(
          longitude: p.longitude, latitude: coastLat, timestamp: p.timestamp, 
          accuracy: p.accuracy, altitude: 0, heading: 0, speed: 0, 
          speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0
        );

        // Update Zone Name immediately
        if (p.longitude < -1.75) {
          currentZoneName.value = "West Zone";
        } else if (p.longitude < 0.00){ 
          currentZoneName.value = "Central Zone";
        } else {
          currentZoneName.value = "East Zone";
        }

        _drawVirtualBuoy();

        mapboxMap?.setCamera(CameraOptions(
          center: Point(coordinates: Position(-1.0, 4.5)), 
          zoom: 7.8, 
        ));
      } else if (userRole.value == 'farmer') {
        // --- FARMER SETUP ---
        mapboxMap?.setCamera(CameraOptions(
          center: Point(coordinates: Position(-1.0, 7.5)), 
          zoom: 6.5, 
        ));
      }else {
        // Public Zoom
        mapboxMap?.setCamera(CameraOptions(center: Point(coordinates: Position(-1.0, 6.5)), zoom: 6.2));
      }

      await mapboxMap?.location.updateSettings(
        LocationComponentSettings(
          enabled: true,
          pulsingEnabled: true,
         pulsingColor: userRole.value == 'fisherfolk' ? Colors.blueAccent.value : (userRole.value == 'public' ? Colors.orange.value : Colors.green.value),
        )
      );
    } catch (e) { 
      debugPrint("Loc error: $e");
      currentZoneName.value = "Location Error"; // Fallback text
    }
  }

  void _drawVirtualBuoy() async {
    if (nearestCoastalPoint == null || _circleManager == null) return;
    await _circleManager?.deleteAll(); 
    double lat = nearestCoastalPoint!.latitude - 0.06;
    double lng = nearestCoastalPoint!.longitude;

    await _circleManager?.create(CircleAnnotationOptions(
      geometry: Point(coordinates: Position(lng, lat)),
      circleColor: Colors.blue.value,
      circleRadius: 8.0,
      circleStrokeWidth: 2.0,
      circleStrokeColor: Colors.white.value,
    ));
  }

  double _getCoastLatitude(double longitude) {
    if (longitude < -2.0) return 4.9; 
    if (longitude < -0.2) return 5.1; 
    return 5.7; 
  }

  // =========================================================
  // 📍 FLY TO LOCATION (UPDATED)
  // =========================================================

  Future<void> flyToUserLocation() async {
    // 1. Check Service
    bool serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.defaultDialog(
        title: "Location is Off",
        middleText: "Please turn on your location settings to find your position.",
        textConfirm: "Go to Settings",
        textCancel: "Cancel",
        confirmTextColor: Colors.white,
        buttonColor: Colors.blue,
        onConfirm: () {
          geo.Geolocator.openLocationSettings();
          Get.back(); // Close dialog
        }
      );
      return;
    }

    // 2. Check Permissions
    var permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
      if (permission == geo.LocationPermission.denied) return;
    }
    
    // 3. Retry Finding Location
    if (userLastKnownPosition == null) {
      Get.showSnackbar(const GetSnackBar(message: "Locating...", duration: Duration(seconds: 1)));
      await _initializeLocation(); // Retry the full init flow
      return;
    }

    // 4. Fly
    if (userLastKnownPosition != null) {
      mapboxMap?.flyTo(
        CameraOptions(
          center: Point(coordinates: Position(userLastKnownPosition!.longitude, userLastKnownPosition!.latitude)),
          zoom: userRole.value == 'fisherfolk' ? 9.0 : 13.0, 
        ),
        MapAnimationOptions(duration: 2000, startDelay: 0)
      );
    }
  }

  // ... [KEEP ALL EXISTING HELPERS] ...
  Future<void> _loadWeatherLayers() async {
    if (mapboxMap == null) return;
    isFrameLoading.value = true;
    await updateMapTime(0);
    isFrameLoading.value = false;
  }

  Future<void> updateMapTime(int forecastMinutes) async {
    if (mapboxMap == null) return;
    currentForecastMin.value = forecastMinutes;
    
    final now = DateTime.now().toUtc().subtract(const Duration(minutes: 45)); 
    final minute = now.minute - (now.minute % 15);
    final timeStr = "${now.year}/${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}/${now.hour.toString().padLeft(2,'0')}/${minute.toString().padLeft(2,'0')}";

    String tileUrl = "$baseUrl/crr/$timeStr/{z}/{x}/{y}.pbf?token=$token";
    if (forecastMinutes > 0) tileUrl += "&forecast=$forecastMinutes";

    try {
      if (await mapboxMap?.style.styleLayerExists("rain-fill") ?? false) {
        await mapboxMap?.style.removeStyleLayer("rain-fill");
      }
      if (await mapboxMap?.style.styleSourceExists("fasta-rain") ?? false) {
        await mapboxMap?.style.removeStyleSource("fasta-rain");
      }
    } catch (e) {
      debugPrint("❌ Error removing layer: $e");
    }

    var sourceJson = {
      "type": "vector",
      "tiles": [tileUrl],
      "minzoom": 0,
      "maxzoom": 4, 
    };
    await mapboxMap?.style.addStyleSource("fasta-rain", jsonEncode(sourceJson));

    var layerJson = {
      "id": "rain-fill",
      "type": "fill",
      "source": "fasta-rain",
      "source-layer": "crr",
      "paint": {
        "fill-color": [
          "match", ["get", "rain_rate"],
          "CRR_02_1", "#2579d4",
          "CRR_1_2", "#2a8cf0",
          "CRR_3_5", "#32CD32",
          "CRR_20_30", "#FB8349",
          "CRR_50_plus", "#B31B27",
          "rgba(0,0,0,0)"
        ],
        "fill-opacity": 0.7
      }
    };
    await mapboxMap?.style.addStyleLayer(jsonEncode(layerJson), null);
  }

  Future<void> onMapTapped(ScreenCoordinate point) async {
    final features = await mapboxMap?.queryRenderedFeatures(
        RenderedQueryGeometry.fromScreenCoordinate(point), 
        RenderedQueryOptions(layerIds: ['rain-fill']),
    );

    if (features != null && features.isNotEmpty) {
      final topFeature = features[0];
      final featureData = topFeature?.queriedFeature.feature as Map?; 

      if (featureData != null) {
        final properties = featureData['properties'] as Map?;
        if (properties != null && properties.containsKey('rain_rate')) {
          String rateCode = properties['rain_rate'].toString();
          selectedWeatherInfo.value = _getReadableRainLabel(rateCode);
          selectedWeatherColor.value = _getRainColor(rateCode);
          return;
        }
      }
    }
    selectedWeatherInfo.value = "";
  }

  void togglePlayback() {
    isPlaying.value = !isPlaying.value;
    if (isPlaying.value) {
      _startPlayback();
    } else{ _playbackTimer?.cancel();}
  }

  void _startPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      int next = currentForecastMin.value + 15;
      if (next > 120) next = 0;
      updateMapTime(next);
    });
  }
  
  void toggleLayerVisibility() {
    showWeatherLayer.value = !showWeatherLayer.value;
    if (showWeatherLayer.value){ updateMapTime(currentForecastMin.value);}
    else{ mapboxMap?.style.removeStyleLayer("rain-fill");}
  }

  String _getReadableRainLabel(String code) {
    switch (code) {
      case 'CRR_02_1': return "Light Drizzle";
      case 'CRR_1_2': return "Light Rain";
      case 'CRR_3_5': return "Moderate Rain";
      case 'CRR_5_7': return "Heavy Rain";
      case 'CRR_7_10': return "Very Heavy Rain";
      case 'CRR_10_15': return "Downpour";
      case 'CRR_20_30': return "Severe Storm";
      case 'CRR_50_plus': return "Catastrophic Rain";
      default: return "Rain Detected";
    }
  }

  Color _getRainColor(String code) {
    switch (code) {
      case 'CRR_02_1': return const Color(0xFF2579d4);
      case 'CRR_1_2': return const Color(0xFF2a8cf0);  
      case 'CRR_3_5': return const Color(0xFF32CD32); 
      case 'CRR_5_7': return const Color(0xFFFB8349); 
      case 'CRR_7_10': return const Color(0xFFFB8349); 
      case 'CRR_20_30': return const Color(0xFFB31B27); 
      case 'CRR_50_plus': return const Color(0xFF8B0000); 
      default: return const Color(0xFF1976D2);
    }
  }
}