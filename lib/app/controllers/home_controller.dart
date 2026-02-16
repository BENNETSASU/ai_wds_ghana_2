import 'dart:async';
import 'dart:convert'; 
import 'package:ai_wds_ghana/app/data/model/advisory_service.dart';
import 'package:ai_wds_ghana/app/data/model/dailyItem.dart';
import 'package:ai_wds_ghana/app/data/model/hourlyItem.dart';
import 'package:ai_wds_ghana/app/data/model/role_model.dart';
import 'package:ai_wds_ghana/app/data/model/sprayinghours.dart';
import 'package:ai_wds_ghana/app/data/model/weather_detailItem.dart';
import 'package:ai_wds_ghana/app/services/advisory_service.dart';
import 'package:ai_wds_ghana/app/services/weather_service.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart'; // <--- 1. IMPORT AUTH SERVICE
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class HomeController extends GetxController {
  final AdvisoryService _advisoryService = AdvisoryService();
  final WeatherService _weatherService = WeatherService();
  
  // 2. FIND AUTH SERVICE
  final AuthService _authService = Get.find<AuthService>(); 

  // ==============================================================================
  // 1. STATE & OBSERVABLES
  // ==============================================================================
  final hourlyForecast = <HourlyItem>[].obs;
  final dailyForecast = <DailyItem>[].obs;
  final weatherDetails = <WeatherDetailItem>[].obs;
  
  var currentIndex = 0.obs;
  late RoleModel userRole; // <--- We will init this in onInit
  
  var location = "Accra, GH".obs; 
  var isLoading = true.obs;
  var greeting = "Good Morning,".obs;
  
  // --- SEARCH STATE ---
  var isSearchActive = false.obs;
  var searchResults = <dynamic>[].obs;
  TextEditingController searchInputController = TextEditingController();
  Timer? _debounce;

  // --- COMMON WEATHER DATA ---
  var currentTemp = "--".obs;
 var  currentTempapparent = "--".obs;
  var weatherDesc = "Loading...".obs;
  var weatherIconCode = 0.obs;
  var rainChance = "0".obs;
  var windSpeed = "0".obs;
  var humidity = "0".obs; 
  var aiAdvisoryList = <Map<String, String>>[].obs;
  var last24hRain = 0.0.obs;
  var currentUvIndex = 0.obs;

  // --- FARMER SPECIFIC DATA ---
  var soilMoisture = 0.5.obs; 
  var sprayingStatus = "Checking...".obs;
  var sprayingMessage = "Analyzing weather data...".obs;
  var isSprayingSafe = false.obs;
  final sprayingForecast = <SprayingHour>[].obs;

  // Mini Cards
  var dryingCondition = "Moderate".obs;
  var dryingColor = Colors.orange.obs;
  var dryingMessage = "Conditions are okay".obs;
  var pestRisk = "Low".obs;
  var pestColor = Colors.green.obs;
  var pestMessage = "No immediate threat".obs;

  // Sunlight & Water Audit
  var sunriseTime = "--:--".obs;
  var daylightDuration = "--h --m".obs;
  var evaporationLevel = "Moderate".obs;
  var evaporationColor = Colors.orange.obs;
  var pastWeekRain = "0".obs;
  var nextWeekRain = "0".obs;
  var waterBalanceMessage = "Analyzing...".obs;
  var waterBalanceColor = Colors.grey.obs;

  // Forecast Lists
  final hourlyList = <HourlyItem>[].obs;
  final tenDayRainfall = <double>[].obs;
  var totalTenDayRain = "0".obs;
  
  // Season
  var currentSeasonTitle = "Loading...".obs;
  var currentSeasonMessage = "".obs;
  var seasonProgress = 0.0.obs;

  // --- SEASONAL STATE ---
var seasonalMonthList = <Map<String, dynamic>>[].obs; // {month: "Aug", rain: 120, temp: 30}
var seasonalOutlookMessage = "Analyzing long-term trends...".obs;
var seasonalTrend = "Stable".obs; // "Wetter", "Drier"

  // Config
  final double _defaultLat = 5.6037;
  final double _defaultLng = -0.1870;
  var farmerTabIndex = 0.obs;

  final FlutterTts _flutterTts = FlutterTts();
  var isSpeaking = false.obs;


// --- MARINE STATE (NEW) ---
  var marineWaveHeight = "0.0".obs;
  var marineWindSpeed = "0".obs;
  var marineWindDir = 0.0.obs; // Degrees
  var marineGusts = "0".obs; // Using wind speed as proxy for now
  var marineVisibility = "High".obs;
  var marineSwellPeriod = "0s".obs;
  var marineWaterTemp = "--".obs;
  var marineCurrentSpeed = "0.0".obs;
  var marineSwellDir = 0.0.obs;
  
  // Safety Flag
  var isRedFlag = false.obs; 
  var safetyMessage = "Safe to Launch".obs;

  // Lists for UI
  var marineHourlyWaves = <double>[].obs; // For Hourly Pills
  var marineHourlyTimes = <String>[].obs; // For Hourly Pills
  var tidePeaks = <Map<String, String>>[].obs; // For Tide List (Time, Height, Type)

  //
var fishingForecast = <Map<String, dynamic>>[].obs; // List of daily ratings

// NEW: Store the full tide curve for the chart
  var marineHourlyTides = <double>[].obs;

  final tenDayRainChance = <int>[].obs;  

  var lifestyleTips = <Map<String, dynamic>>[].obs;


  // ==============================================================================
  // 2. INITIALIZATION & LIFECYCLE
  // ==============================================================================
  @override
  void onInit() {
    super.onInit();
    
    updateGreeting(); 

    // --- UPDATED LOGIC: USE AUTH SERVICE FIRST ---
    
    // 1. Try to get role from Auth Service (Database source)
    String roleString = _authService.currentRole.value;

    // 2. If empty, try to get from Arguments (Navigation source)
    if (roleString.isEmpty && Get.arguments != null) {
       if (Get.arguments is RoleModel) {
         roleString = (Get.arguments as RoleModel).title.toLowerCase();
       } else if (Get.arguments is String) {
         roleString = Get.arguments as String;
       }
    }

    // 3. Convert String -> RoleModel (Handles "Public" default if string is empty)
    userRole = _getRoleModelFromString(roleString);
    
    // ---------------------------------------------

    loadDataForRole(_defaultLat, _defaultLng, cityName: "Accra, GH (Default)");
    _initLocationService();
    _initTts(); 
  }



 // --- REALISTIC FORECAST LOGIC ---
  void _calculateFishingForecast(List<dynamic> waves, List<dynamic> winds, List<dynamic> times) {
    fishingForecast.clear();
    
    // We want a 3-Day Forecast (Today, +1, +2)
    DateTime now = DateTime.now();
    
    for (int i = 0; i < 3; i++) {
      DateTime targetDay = now.add(Duration(days: i));
      String dayLabel = i == 0 ? "Today" : (i == 1 ? "Tomorrow" : _getDayName(targetDay.weekday));
      String dateKey = targetDay.toIso8601String().substring(0, 10); // "2024-02-02"

      // 1. Filter data for this specific day
      List<double> dailyWaves = [];
      List<double> dailyWinds = [];

      for (int j = 0; j < times.length; j++) {
        if (times[j].toString().startsWith(dateKey)) {
          if (j < waves.length) dailyWaves.add((waves[j] as num).toDouble());
          if (j < winds.length) dailyWinds.add((winds[j] as num).toDouble());
        }
      }

      // 2. Calculate Averages (or Max Risk) for the day
      if (dailyWaves.isNotEmpty && dailyWinds.isNotEmpty) {
        double avgWave = dailyWaves.reduce((a, b) => a + b) / dailyWaves.length;
        double maxWind = dailyWinds.reduce((a, b) => a > b ? a : b); // Max wind is safer metric than avg

        // 3. Score Algorithm (Real Physics)
        // Start with 100%
        // Penalty: -20 per meter of wave > 1.5m
        // Penalty: -2 per knot of wind > 10kn
        double score = 100.0;
        
        if (avgWave > 1.5) score -= (avgWave - 1.5) * 40; // Steep penalty for high waves
        if (maxWind > 10) score -= (maxWind - 10) * 2;    // Gradual penalty for wind

        // Determine Rating
        String rating = "Excellent";
        Color color = Colors.green;
        
        if (score < 40 || avgWave > 2.2 || maxWind > 25) { 
          rating = "Poor"; 
          color = Colors.red; 
          score = score.clamp(10, 40); // Cap it low
        } else if (score < 70) { 
          rating = "Fair"; 
          color = Colors.orange; 
        }

        fishingForecast.add({
          "day": dayLabel,
          "score": score.clamp(0, 100),
          "rating": rating,
          "color": color,
          "wave": "${avgWave.toStringAsFixed(1)}m", // Shows avg wave for that day
        });
      }
    }
  }

  String _getDayName(int weekday) {
    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return days[weekday - 1];
  }

  // --- NEW HELPER: Reconstruct RoleModel from String ---
  RoleModel _getRoleModelFromString(String title) {
    // Normalize string to lowercase to prevent bugs
    final cleanTitle = title.toLowerCase().trim();

    switch (cleanTitle) {
      case "farmer":
        return RoleModel(
          title: "Farmer",
          subtitle: "Rainfall, planting dates & pest alerts.",
          icon: PhosphorIcons.plant(PhosphorIconsStyle.fill),
          color: const Color(0xFF2E7D32),
          backgroundColor: const Color(0xFFE8F5E9),
          role: "farmer",
        );
      case "fisherfolk":
        return RoleModel(
          title: "Fisherfolk",
          subtitle: "Wave height, wind speed & safe launch.",
          icon: PhosphorIcons.boat(PhosphorIconsStyle.fill),
          color: const Color(0xFF1565C0),
          backgroundColor: const Color(0xFFE3F2FD),
          role: "fisherfolk",
        );
      default:
        // Default / Public
        return RoleModel(
          title: "Public",
          subtitle: "Daily forecasts, floods & lifestyle.",
          icon: PhosphorIcons.users(PhosphorIconsStyle.fill),
          color: const Color(0xFFE65100),
          backgroundColor: const Color(0xFFFFF3E0),
          role: "public",
        );
    }
  }

  // ==============================================================================
  // 3. MAIN ACTIONS 
  // ==============================================================================

  void changePage(int index) => currentIndex.value = index;
  void setFarmerTab(int index) => farmerTabIndex.value = index;

  void updateGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting.value = "Good Morning,";
    } else if (hour < 17){ greeting.value = "Good Afternoon,";}
    else {greeting.value = "Good Evening,";}
  }

  Future<void> refreshAllData() async {
    isLoading.value = true;
    location.value = "Locating..."; 
    updateGreeting();
    await _initLocationService(); 
    isLoading.value = false;
  }

  // --- Search Logic ---
  void toggleSearch() {
    isSearchActive.value = !isSearchActive.value;
    if (!isSearchActive.value) {
      searchResults.clear();
      searchInputController.clear();
    }
  }

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isNotEmpty) {
        var results = await _weatherService.searchCities(query);
        searchResults.value = results;
      } else {
        searchResults.clear();
      }
    });
  }

  void selectCityLocation(double lat, double lng, String name) {
    location.value = name;
    isSearchActive.value = false;
    searchResults.clear();
    searchInputController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    loadDataForRole(lat, lng, cityName: name);
  }

  void useCurrentLocation() {
    isSearchActive.value = false;
    _initLocationService(); 
  }

  // ==============================================================================
  // 4. THE DATA SWITCHBOARD 
  // ==============================================================================

  Future<void> loadDataForRole(double lat, double lng, {String? cityName}) async {
    isLoading.value = true;
    if (cityName != null) location.value = cityName;
 var   cleantitle = userRole.role.toLowerCase().trim();

    try {
      // Check based on the TITLE from the RoleModel we created
      switch (cleantitle) {
        case "farmer":
          await _fetchFarmingData(lat, lng);
          break;
        case "fisherfolk":
          await _fetchMarineData(lat, lng);
          break;
        default:
          await _fetchGeneralData(lat, lng);
          break;
      }
    } catch (e) {
      debugPrint("Error loading role data: $e");
      Get.snackbar("Error", "Could not load data. Check connection.");
    } finally {
      isLoading.value = false;
    }
  }


void printFullLog(String text) {
  final pattern = RegExp('.{1,800}'); // 800 is the size of each chunk
  pattern.allMatches(text).forEach((match) => debugPrint(match.group(0)));
}


// ==================================================================
// 5. SEASONAL DATA FETCH & PROCESSING
// =================================================================

Future<void> _fetchSeasonalData(double lat, double lng) async {
    final data = await _weatherService.fetchSeasonalForecast(lat, lng);
    if (data.isEmpty || data['daily'] == null) return;

    _processSeasonalData(data);
  }

  void _processSeasonalData(Map<String, dynamic> data) {
    try {
      final daily = data['daily'];
      List<String> dates = List<String>.from(daily['time']);
      List<dynamic> rain = daily['precipitation_sum'];
      List<dynamic> temps = daily['temperature_2m_max'];

      Map<int, double> rainByMonth = {};
      Map<int, double> tempByMonth = {};
      Map<int, int> daysByMonth = {};

      // 1. AGGREGATE DAILY -> MONTHLY
      for (int i = 0; i < dates.length; i++) {
        DateTime date = DateTime.parse(dates[i]);
        int monthKey = date.month; // 1 = Jan, 2 = Feb...

        rainByMonth[monthKey] = (rainByMonth[monthKey] ?? 0) + (rain[i] as num).toDouble();
        tempByMonth[monthKey] = (tempByMonth[monthKey] ?? 0) + (temps[i] as num).toDouble();
        daysByMonth[monthKey] = (daysByMonth[monthKey] ?? 0) + 1;
      }

      // 2. BUILD UI LIST (Next 6 Months)
      seasonalMonthList.clear();
      DateTime cursor = DateTime.now();
      
      // Calculate Season Status based on Month 1 (Next 30 Days)
      double nextMonthRain = rainByMonth[cursor.month] ?? 0;
      
      for (int i = 0; i < 6; i++) {
        int m = cursor.month;
        double totalRain = rainByMonth[m] ?? 0;
        double avgTemp = (tempByMonth[m] ?? 0) / (daysByMonth[m] ?? 1);
        
        seasonalMonthList.add({
          "month": _getMonthName(m), // Helper: 1->"Jan"
          "full_month": _getFullMonthName(m), // Helper: 1->"January"
          "rain": totalRain,
          "temp": avgTemp,
          "is_wet": totalRain > 100 // Threshold for "Wet Season" in Ghana
        });
        
        // Move to next month
        cursor = DateTime(cursor.year, cursor.month + 1, 1);
      }

      // 3. DETERMINE SEASON TITLE & MESSAGE (Data Driven)
      // Logic: If next 30 days > 100mm rain -> Wet Season. Else -> Dry/Minor.
      if (nextMonthRain > 120) {
        currentSeasonTitle.value = "Major Rainy Season";
        currentSeasonMessage.value = "Heavy rains expected (${nextMonthRain.round()}mm). Plant water-intensive crops.";
        seasonProgress.value = 0.8; // High intensity
        seasonalTrend.value = "Wetter than usual";
      } else if (nextMonthRain > 50) {
        currentSeasonTitle.value = "Minor / Transition";
        currentSeasonMessage.value = "Moderate rains (${nextMonthRain.round()}mm). Good for quick-maturing crops.";
        seasonProgress.value = 0.5;
        seasonalTrend.value = "Normal";
      } else {
        currentSeasonTitle.value = "Dry Season";
        currentSeasonMessage.value = "Low rainfall (${nextMonthRain.round()}mm). Focus on irrigation and harvesting.";
        seasonProgress.value = 0.2;
        seasonalTrend.value = "Drier";
      }
      
      seasonalOutlookMessage.value = "Based on long-range forecasts, rainfall will peak in ${seasonalMonthList.reduce((a, b) => a['rain'] > b['rain'] ? a : b)['full_month']}.";

    } catch (e) {
      debugPrint("Seasonal Calc Error: $e");
    }
  }

  String _getMonthName(int m) {
    const months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
    return months[m-1];
  }
  
  String _getFullMonthName(int m) {
    const months = ["January","February","March","April","May","June","July","August","September","October","November","December"];
    return months[m-1];
  }

  // ==============================================================================
  // 5. SPECIFIC LOADERS
  // ==============================================================================
 Future<void> _fetchFarmingData(double lat, double lng) async {
    final data = await _weatherService.fetchFarmerWeatherData(lat, lng);
    printFullLog("🚀 FULL FARMER DATA: ${json.encode(data['current'])}");
    // 1. Process Core Weather (Temp/Wind)
    _processCoreWeather(data);

    // 2. GET SOIL MOISTURE (Directly from "Current" block - Most Accurate)
    if (data['current'] != null && data['current']['soil_moisture_0_to_1cm'] != null) {
       soilMoisture.value = (data['current']['soil_moisture_0_to_1cm'] as num).toDouble();
    } 
    // Fallback if 'current' is missing soil data:
    else if (data['hourly'] != null) {
       // Find the index for right now
       List<String> times = List<String>.from(data['hourly']['time']);
       String currentHourStr = "${DateTime.now().toIso8601String().substring(0, 13)}:00";
       int idx = times.indexWhere((t) => t.startsWith(currentHourStr));
       if (idx != -1 && data['hourly']['soil_moisture_0_to_1cm'] != null) {
          soilMoisture.value = (data['hourly']['soil_moisture_0_to_1cm'][idx] as num).toDouble();
       }
    }

    // 3. GET RAIN CHANCE (From Hourly Forecast)
    if (data['hourly'] != null) {
      final hourly = data['hourly'];
      List<String> times = List<String>.from(hourly['time']);
      
      // Calculate "Now" Index
      String currentHourStr = "${DateTime.now().toIso8601String().substring(0, 13)}:00";
      int currentIndex = times.indexWhere((t) => t.startsWith(currentHourStr));
      if (currentIndex == -1) currentIndex = 0;

      if (hourly['precipitation_probability'] != null) {
         List probList = hourly['precipitation_probability'];
         if (currentIndex < probList.length) {
           rainChance.value = (probList[currentIndex] as num).toString(); 
         }
      }
    }
     _fetchSeasonalData(lat, lng);
    _analyzeSprayingConditions(data);
    _processFarmerForecastData(data);
    _processDailyAudit(data); 
    _generateAIAdvisory();
   
  }

  Future<void> _fetchMarineData(double lat, double lng) async {
    final data = await _weatherService.fetchMarineWeatherData(lat, lng);
 printFullLog("🚀 FULL FISHERFOLK DATA: ${json.encode(data)}");


    if (data.isNotEmpty) {
      // 1. Current Stats
      double wh = (data['current_wave_height'] as num).toDouble();
      double ws = (data['current_wind_speed'] as num).toDouble();
      double wd = (data['current_wind_dir'] as num).toDouble();
      double vis = (data['hourly_vis'][0] as num).toDouble(); // Current hour vis
      
      marineWaveHeight.value = wh.toStringAsFixed(1);
      marineWindSpeed.value = ws.roundToDouble().toString();
      debugPrint("Wind Speed: $marineWindSpeed");
      marineWindDir.value = wd;
      marineSwellPeriod.value = "${data['current_swell_period']}s";
      marineWaterTemp.value = "${data['current_water_temp']}°C";
      marineCurrentSpeed.value = "${data['current_ocean_current']} m/s";
      marineSwellDir.value = (data['current_swell_dir'] as num).toDouble();

      // debugPrint("Marine Data Fetched: WH=$wh, WS=$ws, WD=$wd, VIS=$vis");

      // 2. Visibility Logic
      if (vis > 10000) {
        marineVisibility.value = "High";
      } else if (vis > 5000){ marineVisibility.value = "Medium";}
      else{ marineVisibility.value = "Low";}

      // 3. Safety Logic (Red Flag)
      if (wh > 2.5 || ws > 30) {
        isRedFlag.value = true;
        safetyMessage.value = "Red Flag: Do Not Launch";
      } else if (wh > 1.8 || ws > 20) {
        isRedFlag.value = false; // Yellow internally
        safetyMessage.value = "Caution: Rough Seas";
      } else {
        isRedFlag.value = false;
        safetyMessage.value = "Green Flag: Safe";
      }

      // 4. Hourly Waves (Next 8 hours)
      List<dynamic> waves = data['hourly_wave'];
      List<dynamic> times = data['hourly_time'];
      // 4b. Hourly Tides (Next 24 hours for the chart)
      List<dynamic> tideRaw = data['hourly_tide'];
      marineHourlyTides.clear();
      // Find current hour index
      String nowStr = DateTime.now().toIso8601String().substring(0, 13);
      int startIndex = times.indexWhere((t) => t.toString().startsWith(nowStr));
      if (startIndex == -1) startIndex = 0;

      marineHourlyWaves.clear();
      marineHourlyTimes.clear();
      for (int i = startIndex; i < startIndex + 8 && i < waves.length; i++) {
        marineHourlyWaves.add((waves[i] as num).toDouble());
        // Parse "2024-01-30T14:00" -> "14:00"
        marineHourlyTimes.add(times[i].toString().split('T')[1]);
      }

for (int i = startIndex; i < startIndex + 24 && i < tideRaw.length; i++) {
        marineHourlyTides.add((tideRaw[i] as num).toDouble());
      }
      // 5. Calculate Tides (Peaks/Troughs)
      _calculateTides(data['hourly_tide'], data['hourly_time']);
      // PASS REAL DATA TO CALCULATOR
      _calculateFishingForecast(
        data['hourly_wave'], 
        data['hourly_wind'], 
        data['hourly_time']
      );
    }
    // --- NEW: GENERATE THE ADVICE CARDS ---
      _generateAIAdvisory();
  }

  // Add this inside HomeController

  void _calculateTides(List<dynamic> levels, List<dynamic> times) {
    tidePeaks.clear();
    
    // We scan the list to find where values go UP then DOWN (Peak)
    // or DOWN then UP (Trough)
    for (int i = 1; i < levels.length - 1; i++) {
      // Use logic to handle nulls safely
      if (levels[i-1] == null || levels[i] == null || levels[i+1] == null) continue;

      double prev = (levels[i - 1] as num).toDouble();
      double curr = (levels[i] as num).toDouble();
      double next = (levels[i + 1] as num).toDouble();

      String rawTime = times[i].toString(); // "2024-01-30T14:00"
      String timeStr = rawTime.split('T')[1]; // "14:00"
      
      // HIGH TIDE (Peak)
      if (curr > prev && curr > next) {
        tidePeaks.add({
          'type': 'High Tide', 
          'time': timeStr, 
          'height': '${curr.toStringAsFixed(1)}m'
        });
      }
      // LOW TIDE (Trough)
      else if (curr < prev && curr < next) {
        tidePeaks.add({
          'type': 'Low Tide', 
          'time': timeStr, 
          'height': '${curr.toStringAsFixed(1)}m'
        });
      }
      
      // Stop after finding the next 3 events to keep UI clean
      if (tidePeaks.length >= 3) break; 
    }
  }

   
  // ==============================================================================
  // 6. DATA PROCESSING HELPERS
  // ==============================================================================

  void _processCoreWeather(Map<String, dynamic> data) {
    if (data['current'] != null) {
      final current = data['current'];
      final temp = current['temperature_2m'];
      final wind = current['wind_speed_10m'];
      final hum = current['relative_humidity_2m'];
      final code = current['weather_code'];

      currentTemp.value = temp != null ? (temp as num).round().toString() : "--";
      windSpeed.value = wind != null ? (wind as num).toString() : "0";
      humidity.value = hum != null ? (hum as num).toString() : "0";
      
      int wmoCode = code != null ? (code as int) : 0;
      weatherIconCode.value = wmoCode;
      weatherDesc.value = _getWmoDescription(wmoCode);
    }
  }

    void _processDailyAudit(Map<String, dynamic> data) {
    if (data['daily'] != null) {
      final daily = data['daily'];
      List<String> dates = List<String>.from(daily['time']);
      List<dynamic> rainSums = daily['precipitation_sum'];
      
      // 1. Find Anchors
      String todayStr = DateTime.now().toIso8601String().substring(0, 10);
      int todayIndex = dates.indexOf(todayStr);

      // 2. Yesterday's Rain
      if (todayIndex > 0) {
        last24hRain.value = (rainSums[todayIndex - 1] as num).toDouble();
      } else {
        last24hRain.value = 0.0; 
      }

      // 3. Weekly Audit (Past vs Next)
      if (todayIndex != -1) {
        // A. Past 7 Days
        double pastTotal = 0;
        int startPast = todayIndex - 7;
        if (startPast < 0) startPast = 0;
        for (int i = startPast; i < todayIndex; i++) {
           pastTotal += (rainSums[i] as num).toDouble();
        }
        pastWeekRain.value = pastTotal.toStringAsFixed(1);

        // B. Next 7 Days
        double nextTotal = 0;
        for (int i = todayIndex; i < todayIndex + 7; i++) {
           if (i < rainSums.length) nextTotal += (rainSums[i] as num).toDouble();
        }
        nextWeekRain.value = nextTotal.toStringAsFixed(1);

        // C. Audit Message
        double totalAvailable = pastTotal + nextTotal;
        if (pastTotal < 10) {
          waterBalanceMessage.value = "Water Deficit: Last week was dry.";
          waterBalanceColor.value = Colors.red;
        } else if (totalAvailable > 100) {
           waterBalanceMessage.value = "Flood Risk: High accumulation.";
           waterBalanceColor.value = Colors.orange;
        } else {
           waterBalanceMessage.value = "Healthy Balance.";
           waterBalanceColor.value = Colors.green;
        }
      }

      // 4. Sunlight (Today)
      if (daily['sunrise'] != null && todayIndex < daily['sunrise'].length) {
         DateTime rise = DateTime.parse(daily['sunrise'][todayIndex]); 
         DateTime set = DateTime.parse(daily['sunset'][todayIndex]);
         String minute = rise.minute.toString().padLeft(2, '0');
         sunriseTime.value = "${rise.hour}:$minute AM";
         Duration diff = set.difference(rise);
         daylightDuration.value = "${diff.inHours}h ${diff.inMinutes % 60}m";
      }

      // 5. Evaporation (Today)
      if (daily['et0_fao_evapotranspiration'] != null && todayIndex < daily['et0_fao_evapotranspiration'].length) {
         double et0 = (daily['et0_fao_evapotranspiration'][todayIndex] as num).toDouble();
         if (et0 > 5.0) {
           evaporationLevel.value = "High";
           evaporationColor.value = Colors.red;
         } else if (et0 < 3.0) {
           evaporationLevel.value = "Low";
           evaporationColor.value = Colors.green;
         } else {
           evaporationLevel.value = "Moderate";
           evaporationColor.value = Colors.orange;
         }
      }
    }
    
    // 6. Drying Conditions
    double hum = double.tryParse(humidity.value) ?? 0;
    if (hum > 75 || rainChance.value != "0") {
      dryingCondition.value = "Poor";
      dryingColor.value = Colors.red;
      dryingMessage.value = "Too humid.";
    } else if (hum < 50) {
      dryingCondition.value = "Excellent";
      dryingColor.value = Colors.green;
      dryingMessage.value = "Fast drying.";
    } else {
      dryingCondition.value = "Moderate";
      dryingColor.value = Colors.orange;
      dryingMessage.value = "Standard conditions.";
    }
  }

  void _analyzeSprayingConditions(Map<String, dynamic> data) {
    try {
      final hourly = data['hourly'];
      List<String> times = List<String>.from(hourly['time']);
      List<dynamic> winds = hourly['wind_speed_10m'];
      List<dynamic> rains = hourly['precipitation_probability'];

      DateTime now = DateTime.now();
      String currentHourStr = now.toIso8601String().substring(0, 13);
      int startIndex = times.indexWhere((t) => t.startsWith(currentHourStr));
      if (startIndex == -1) startIndex = 0;

      sprayingForecast.clear();
      for (int i = startIndex; i < startIndex + 6; i++) {
        if (i >= times.length) break;
        String rawTime = times[i]; 
        String hourOnly = rawTime.split('T')[1].substring(0, 5); 
        double wind = (winds[i] as num).toDouble();
        double rainProb = (rains[i] as num).toDouble();

        bool isSafe = true;
        String reason = "Safe";
        if (rainProb > 40) { isSafe = false; reason = "Rain"; }
        else if (wind > 15) { isSafe = false; reason = "Windy"; }

        sprayingForecast.add(SprayingHour(hourOnly, isSafe, reason));
      }

      bool anyUnsafe = sprayingForecast.take(4).any((item) => !item.isSafe);
      if (anyUnsafe) {
        isSprayingSafe.value = false;
        var badHour = sprayingForecast.firstWhere((item) => !item.isSafe);
        if (badHour.reason == "Rain") {
          sprayingStatus.value = "DO NOT SPRAY";
          sprayingMessage.value = "Rain expected at ${badHour.time}.";
        } else {
          sprayingStatus.value = "HIGH WIND RISK";
          sprayingMessage.value = "High winds at ${badHour.time}.";
        }
      } else {
        isSprayingSafe.value = true;
        sprayingStatus.value = "SAFE TO SPRAY";
        sprayingMessage.value = "Conditions are calm and dry.";
      }
    } catch (e) {
      debugPrint("Spraying error: $e");
    }
  }

    void _processFarmerForecastData(Map<String, dynamic> data) {
    // --- HOURLY FORECAST (Next 12 Hours) ---
    try {
      final hourly = data['hourly'];
      List<String> times = List<String>.from(hourly['time']);
      List<dynamic> temps = hourly['temperature_2m'];
      List<dynamic> codes = hourly['weather_code'];
      
      // Find "Now" Index
      String currentHourStr = "${DateTime.now().toIso8601String().substring(0, 13)}:00";
      int startIndex = times.indexWhere((t) => t.startsWith(currentHourStr));
      if (startIndex == -1) startIndex = 0; 

      hourlyList.clear();
      for (int i = startIndex; i < startIndex + 12; i++) {
        if (i >= times.length) break;
        String rawTime = times[i];
        String hourOnly = rawTime.split('T')[1];
        int code = (codes[i] as num).toInt(); 
        
        hourlyList.add(HourlyItem(
          i == startIndex ? "Now" : hourOnly, 
          "${temps[i].round()}°", 
          _getIconForCode(code),
          code 
        ));
      }
    } catch (e) {
      debugPrint("Hourly error: $e");
    }

    // --- DAILY FORECAST (Next 10 Days) --- 
  try {
    final daily = data['daily'];
    List<String> dates = List<String>.from(daily['time']);
    List<dynamic> probs = daily['precipitation_probability_max']; // Get Probabilities

    String todayStr = DateTime.now().toIso8601String().substring(0, 10);
    int todayIndex = dates.indexOf(todayStr);
    if (todayIndex == -1) todayIndex = 0; 

    tenDayRainChance.clear(); // Clear the chance list

    for (int i = todayIndex; i < todayIndex + 10; i++) {
      if (i >= probs.length) break;
      // Store as Integer (e.g., 85)
      tenDayRainChance.add((probs[i] as num).toInt());
    }
    // Note: We don't need totalTenDayRain anymore for this specific view, 
    // but you can keep it if used elsewhere.
  } catch (e) {
    debugPrint("Daily error: $e");
  }
     
  }



 // 🏙️ PUBLIC SPECIFIC PROCESSOR
  // Updates 'hourlyForecast', 'dailyForecast', AND 'weatherDetails'
  void _processPublicForecastData(Map<String, dynamic> data) {
    
    // 1. HOURLY FORECAST (Next 24 Hours)
    try {
      final hourly = data['hourly'];
      List<String> times = List<String>.from(hourly['time']);
      List<dynamic> temps = hourly['temperature_2m'];
      List<dynamic> codes = hourly['weather_code'];
      // --- NEW: Extract extra data lists ---
      List<dynamic> probs = hourly['precipitation_probability'] ?? List.filled(times.length, 0);
      List<dynamic> hums = hourly['relative_humidity_2m'] ?? List.filled(times.length, 0);
      debugPrint("relative_humidity_2m: ${hourly['relative_humidity_2m']}");
      List<dynamic> winds = hourly['wind_speed_10m'] ?? List.filled(times.length, 0.0);
      
      String currentHourStr = "${DateTime.now().toIso8601String().substring(0, 13)}:00";
      int startIndex = times.indexWhere((t) => t.startsWith(currentHourStr));
      if (startIndex == -1) startIndex = 0; 

      hourlyForecast.clear(); // Clear Public UI List
      
      for (int i = startIndex; i < startIndex + 24; i++) { 
        if (i >= times.length) break;
        String rawTime = times[i];
        String hourOnly = rawTime.split('T')[1];
        int code = (codes[i] as num).toInt(); 
        
        hourlyForecast.add(HourlyItem(
          i == startIndex ? "Now" : hourOnly, 
          "${temps[i].round()}°", 
          _getIconForCode(code),
          code,
          // --- NEW: Passing real data ---
          rainChance: (probs[i] as num).toInt(),
          humidity: (hums[i] as num).toInt(),
          windSpeed: (winds[i] as num).toDouble(), 
        ));
      }
    } catch (e) {
      debugPrint("Public Hourly error: $e");
    }

    // 2. DAILY FORECAST (Changed 5 -> 7 Days)
    try {
      final daily = data['daily'];
      List<String> dates = List<String>.from(daily['time']);
      List<dynamic> minTemps = daily['temperature_2m_min'];
      List<dynamic> maxTemps = daily['temperature_2m_max'];
      List<dynamic> codes = daily['weather_code'];

      String todayStr = DateTime.now().toIso8601String().substring(0, 10);
      int todayIndex = dates.indexOf(todayStr);
      if (todayIndex == -1) todayIndex = 0;

      dailyForecast.clear(); 

      // CHANGED: Loop 7 times instead of 5
      for (int i = todayIndex; i < todayIndex + 7; i++) { 
        if (i >= dates.length) break;
        DateTime date = DateTime.parse(dates[i]);
        String dayName = _getDayName(date.weekday); 
        int code = (codes[i] as num).toInt();

        dailyForecast.add(DailyItem(
          dayName,
          "${minTemps[i].round()}°",
          "${maxTemps[i].round()}°",
          _getIconForCode(code),
          code 
        ));
      }
    } catch (e) {
      debugPrint("Public Daily error: $e");
    }

    // 3. RAIN CHANCE GRAPH DATA (New Section for Public)
    try {
      final daily = data['daily'];
      List<dynamic> probs = daily['precipitation_probability_max']; 
      
      String todayStr = DateTime.now().toIso8601String().substring(0, 10);
      int todayIndex = (daily['time'] as List).indexOf(todayStr);
      if (todayIndex == -1) todayIndex = 0;

      tenDayRainChance.clear(); // Reusing the shared variable
      for (int i = todayIndex; i < todayIndex + 7; i++) {
        if (i >= probs.length) break;
        tenDayRainChance.add((probs[i] as num).toInt());
      }
    } catch (e) {
      debugPrint("Public Rain Graph error: $e");
    }

    // =======================================================
    // 4. WEATHER DETAILS GRID (THIS WAS MISSING!) 
    // =======================================================
    try {
      final current = data['current'];
      final daily = data['daily'];

      // A. Extract Values
      String humVal = "${current['relative_humidity_2m'] ?? 0}";
      String windVal = "${current['wind_speed_10m'] ?? 0}";
      
      // B. Calculate UV (Index 1 is Today because past_days=1)
      String uvVal = "Low";
      if (daily['uv_index_max'] != null) {
         List uvList = daily['uv_index_max'];
         double uvNum = (uvList.length > 1) ? (uvList[1] as num).toDouble() : 0.0;
         if (uvNum > 8) uvVal = "Very High";
         else if (uvNum > 5) uvVal = "High";
         else if (uvNum > 2) uvVal = "Moderate";
      }

      // C. Calculate Rain Volume
      String rainVal = "0";
      if (daily['precipitation_sum'] != null) {
         List rainList = daily['precipitation_sum'];
         double rainNum = (rainList.length > 1) ? (rainList[1] as num).toDouble() : 0.0;
         rainVal = rainNum.toStringAsFixed(1);
      }

      // D. POPULATE THE LIST THE UI IS LISTENING TO
      weatherDetails.value = [
        WeatherDetailItem("Humidity", humVal, "%", PhosphorIcons.drop(PhosphorIconsStyle.bold), Colors.blue),
        WeatherDetailItem("Wind", windVal, "km/h", PhosphorIcons.wind(PhosphorIconsStyle.bold), Colors.teal),
        WeatherDetailItem("UV Index", uvVal, "", PhosphorIcons.sun(PhosphorIconsStyle.bold), Colors.orange),
        WeatherDetailItem("Rain Vol", rainVal, "mm", PhosphorIcons.cloudRain(PhosphorIconsStyle.bold), Colors.indigo),
      ];

    } catch (e) {
      debugPrint("Weather Details error: $e");
    }



  }

   
 Future<void> _fetchGeneralData(double lat, double lng) async {
    try {
      final data = await _weatherService.fetchGeneralWeatherData(lat, lng);
      
      if (data.isEmpty) return;

      if (data['current']['apparent_temperature'] != null) {
         currentTempapparent.value = "${data['current']['apparent_temperature']}°"; 
      }
      _processCoreWeather(data);

      // --- FIX STARTS HERE: Extract Rain Chance for Public Users ---
      if (data['hourly'] != null && data['hourly']['precipitation_probability'] != null) {
         List<dynamic> probs = data['hourly']['precipitation_probability'];
         List<String> times = List<String>.from(data['hourly']['time']);
         
         // Find current hour index
         String currentHourStr = DateTime.now().toIso8601String().substring(0, 13); // e.g. "2024-01-30T10"
         int idx = times.indexWhere((t) => t.startsWith(currentHourStr));
         
         debugPrint("probability of rain: $probs");
         
         if (idx != -1 && idx < probs.length) {
            rainChance.value = (probs[idx] as num).round().toString();
         } else if (probs.isNotEmpty) {
            // Fallback to first item if time match fails
            rainChance.value = (probs[0] as num).round().toString();
         }
      }
      // --- FIX ENDS HERE ---

      // FIX: Call the NEW Public Processor
      _processPublicForecastData(data); 
      
      _processDailyAudit(data);

      // 1. CAPTURE REAL UV INDEX (Index 1 is Today)
      if (data['daily'] != null && data['daily']['uv_index_max'] != null) {
        List uvList = data['daily']['uv_index_max'];
        if (uvList.length > 1) {
          // UPDATE: Save to the global variable so _generateAIAdvisory can see it later
          currentUvIndex.value = (uvList[1] as num).round(); 
        }
      }

       debugPrint("rain chance: ${rainChance.value}"); // This should now print the correct value

      // 2. USE REAL DATA FOR LIFESTYLE TIPS
      int rainChanceVal = int.tryParse(rainChance.value) ?? 0;
      double currentTempVal = double.tryParse(currentTemp.value.replaceAll('°', '')) ?? 30.0;
      double humidityVal = double.tryParse(humidity.value) ?? 0.0;
      double windVal = double.tryParse(windSpeed.value) ?? 0.0;

      lifestyleTips.value = _advisoryService.generateLifestyleAdvice(
        rainChance: rainChanceVal,
        temp: currentTempVal,
        humidity: humidityVal,
        windSpeed: windVal,
        uvIndex: currentUvIndex.value, 
      );

      // 3. GENERATE ADVISORY
      _generateAIAdvisory();

    } catch (e) {
      debugPrint("❌ General Data Error: $e");
    }
  }
  // ==============================================================================
  // 7. LOCATION & PERMISSIONS
  // ==============================================================================

  Future<void> _initLocationService() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return; 

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition();
      
      if (location.value.contains("Default")) {
         location.value = "Lat:${position.latitude.toStringAsFixed(2)}";
      }
      
      loadDataForRole(position.latitude, position.longitude);

    } catch (e) {
      debugPrint("Location error: $e");
    }
  }

  // ==============================================================================
  // 8. UTILS
  // ==============================================================================
 

  IconData _getIconForCode(int code) {
    if (code < 3) return Icons.wb_sunny;
    if (code < 50) return Icons.cloud;
    if (code < 80) return Icons.water_drop;
    return Icons.flash_on;
  }

  String _getWmoDescription(int code) {
    if (code <= 1) return "Clear Sky";
    if (code <= 3) return "Partly Cloudy";
    if (code <= 45) return "Foggy";
    if(code == 51) return "Light Drizzle";
    if (code == 53) return "Moderate Drizzle";
    if (code == 55) return "Dense Drizzle";
    if (code <= 56) return "Drizzle";
    if (code == 61) return "Slight Rain";
    if (code == 63) return "Moderate Rain";
    if (code == 65) return "Heavy Rain";
    if (code <= 66) return "Rainy";
    if (code == 80) return "Slight Shower";
    if (code == 81) return "Moderate Shower";
    if (code == 82) return "Heavy Shower";
    if (code <= 86) return "Showers";
    if (code == 95) return "Slight Stormy";
    if (code <= 96) return "Severe Stormy";
    return "Variable";
  }

  void _initTts() async {
    await _flutterTts.setLanguage("en-GH"); 
    await _flutterTts.setSpeechRate(0.5);   
    await _flutterTts.setPitch(1.0);
    
    var languages = await _flutterTts.getLanguages;
    if (!languages.contains("en-GH")) {
      await _flutterTts.setLanguage("en-US");
    }
  }

    
    // --- ADVANCED AUDIO INTELLIGENCE ---
Future<void> speakDailySummary() async {
    // 1. Toggle Off if speaking
    if (isSpeaking.value) {
      await _flutterTts.stop();
      isSpeaking.value = false;
      return;
    }

    isSpeaking.value = true;
    
    // 2. Generate Smart Script
    String script = "";
    String timeGreeting = _getTimeBasedGreeting();

    // --- UPDATED SWITCH LOGIC ---
    switch (userRole.role) {
      case "fisherfolk":
        script = _generateSmartFisherScript(timeGreeting);
        break;
      case "farmer":
        script = _generateSmartFarmerScript(timeGreeting);
        break;
      case "public":
      default:
        script = _generateSmartPublicScript(timeGreeting); // <--- CALL NEW FUNCTION
        break;
    }

    // 3. Configure Voice
    await _flutterTts.setSpeechRate(0.5); 
    await _flutterTts.setPitch(1.0);
    
    // 4. Speak
    await _flutterTts.speak(script);
    
    _flutterTts.setCompletionHandler(() {
      isSpeaking.value = false;
    });
  }

  // ----------------------------------------------------------------------
  // 🧠 ADVANCED FISHER INTELLIGENCE SCRIPT
  // ----------------------------------------------------------------------
  String _generateSmartFisherScript(String greeting) {
    StringBuffer sb = StringBuffer();

    // 1. DATA PARSING
    double wave = double.tryParse(marineWaveHeight.value) ?? 0.0;
    double wind = double.tryParse(marineWindSpeed.value) ?? 0.0;
    double gusts = double.tryParse(marineGusts.value) ?? 0.0;
    double current = double.tryParse(marineCurrentSpeed.value.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    String tempClean = marineWaterTemp.value.replaceAll(RegExp(r'[^0-9.]'), '');
    double temp = double.tryParse(tempClean) ?? 26.0;
    double dir = marineWindDir.value; 

    // 2. GREETING & URGENCY
    sb.write("$greeting, Boss! ");

    // A. RED FLAG (Immediate Stop)
    if (isRedFlag.value) {
      sb.write("WARNING! Red Flag Alert. Do not move your canoe today. ");
      sb.write("Waves are ${wave.toStringAsFixed(1)} meters and very dangerous. Stay on the beach. ");
      return sb.toString(); // Stop script here for safety emphasis
    }

    // B. HIDDEN DANGERS (Gusts & Shore Break)
    bool isRough = false;
    
    // Gusts Logic: "Wind is 10kn, but gusts are 30kn" -> Dangerous
    if (gusts > (wind + 12)) {
      sb.write("Be very careful. The average wind is okay, but sudden gusts of ${gusts.toInt()} knots are hitting the sea. This can tip your boat. ");
      isRough = true;
    } 
    // Shore Break Logic: South Winds (160-200°) hit Ghana's coast directly
    else if (dir >= 160 && dir <= 200 && wave > 1.5) {
      sb.write("Caution. The swell is coming directly from the South. The waves will break very hard on the beach when you try to land. ");
      isRough = true;
    } else {
      sb.write("The sea is calm and conditions are good for launching. ");
    }

    // C. OPERATIONS (Fuel & Visibility)
    // Strong current = Burn more fuel
    if (current > 0.5) {
      sb.write("Notice: The ocean current is strong today. You will burn more premix fuel to reach your destination. Plan accordingly. ");
    }

    if (marineVisibility.value == "Low") {
      sb.write("Also, visibility is poor due to fog. Keep your whistle ready to signal other boats. ");
    }

    // D. FISHING INTELLIGENCE (The "Money" Advice)
    sb.write(" regarding the catch: ");
    
    if (temp >= 23 && temp <= 26) {
      sb.write("The water is cool at ${temp.toInt()} degrees. This is perfect for Sardinella and Herring. Expect them near the surface. ");
    } else if (temp > 28) {
      sb.write("The water is warm. Fish like Sardinella will dive deep to find cool water. You may need to lower your nets. ");
    } else {
      sb.write("Water temperature is normal. ");
    }

    return sb.toString();
  }
   // ----------------------------------------------------------------------
  // 🧠 ADVANCED FARMER INTELLIGENCE SCRIPT
  // ----------------------------------------------------------------------
  String _generateSmartFarmerScript(String greeting) {
    StringBuffer sb = StringBuffer();
    
    // 1. DATA EXTRACTION & CLEANING
    double temp = double.tryParse(currentTemp.value) ?? 30.0;
    double wind = double.tryParse(windSpeed.value) ?? 0.0;
    int rainProb = int.tryParse(rainChance.value) ?? 0;
    double moisture = soilMoisture.value;
    
    // 2. CONTEXTUAL GREETING
    // "Good Morning, My Boss." adds a respectful, localized touch.
    sb.write("$greeting, My Boss. ");

    // 3. THE "HEADLINE" (The most important thing to know immediately)
    bool isUrgent = false;
    
    if (rainProb > 70) {
      sb.write("Alert! Heavy rain is expected today. Field work may be difficult. ");
      isUrgent = true;
    } else if (temp > 33) {
      sb.write("Warning. Today will be extremely hot. Please plan for heat safety. ");
      isUrgent = true;
    } else if (wind > 20) {
      sb.write("Caution. Strong winds are detected today. ");
      isUrgent = true;
    } else {
      sb.write("Today looks like an excellent day for field activities. ");
    }

    // 4. THE ACTION PLAN (Spraying & Fertilizer Logic)
    // Only mention if relevant (Don't bore the user if everything is normal)
    
    if (wind > 15 || rainProb > 40) {
      sb.write("Regarding chemical application: ");
      if (wind > 15) {
        sb.write("Do not spray right now. Winds are at ${wind.toInt()} kilometers per hour, which causes drift wastage. ");
      } else {
        sb.write("Avoid spraying. The rain risk is high, and chemicals will wash off. ");
      }
    } else if (!isUrgent) {
      // If it's a good day, explicitly say it's safe
      sb.write("Conditions are perfect for spraying or fertilizer application if needed. ");
    }

    // 5. SOIL & IRRIGATION "ECONOMICS"
    // Connects Soil Moisture + Future Rain to save money
    sb.write("Checking your soil status: ");
    
    if (moisture < 0.3) {
      // Soil is dry... but is rain coming?
      if (rainProb > 50) {
        sb.write("Your soil is dry, but heavy rain is forecasted. Hold off on irrigation to save fuel money. Let nature do the work. ");
      } else {
        sb.write("Your soil is critically dry and no rain is promised. Please irrigate immediately to prevent crop stress. ");
      }
    } else if (moisture > 0.8) {
      sb.write("The ground is saturated. Ensure your drainage channels are clear to prevent root rot. ");
    } else {
      sb.write("Moisture levels are optimal. No action is required. ");
    }

    // 6. AI INTELLIGENCE SUMMARY
    // Reads the top advisory card if available
    if (aiAdvisoryList.isNotEmpty) {
      String tip = aiAdvisoryList[0]['message']!;
      // Clean up technical text for speech if needed
      sb.write("Finally, my smart analysis suggests: $tip");
    }

    return sb.toString();
  }

// ----------------------------------------------------------------------
  // 🧠 ADVANCED PUBLIC INTELLIGENCE SCRIPT (Urban/Lifestyle Focus)
  // ----------------------------------------------------------------------
  String _generateSmartPublicScript(String greeting) {
    StringBuffer sb = StringBuffer();

    // 1. DATA PARSING
    double temp = double.tryParse(currentTemp.value.replaceAll('°', '')) ?? 30.0;
    int rainProb = int.tryParse(rainChance.value) ?? 0;
    double wind = double.tryParse(windSpeed.value) ?? 0.0;
    // We infer UV/Heat stress from temp for the script if UV isn't explicitly stored in a simple var
    bool isScorching = temp > 32; 

    // 2. GREETING
    sb.write("$greeting. ");

    // 3. THE "HEADLINE" (Safety & Comfort)
    bool isUrgent = false;

    // A. Flood & Rain Risk (High priority in cities like Accra)
    if (rainProb > 60) {
      sb.write("Heads up! There is a high chance of rain today. Urban flooding is possible in low-lying areas. ");
      isUrgent = true;
    } 
    // B. Extreme Heat
    else if (isScorching) {
      sb.write("It is going to be a scorching hot day. The sun is very aggressive. ");
      isUrgent = true;
    } 
    // C. Good Weather
    else {
      sb.write("The weather looks calm and favorable today. ");
    }

    // 4. COMMUTE & MOVEMENT (Traffic & "Okada" Logic)
    if (rainProb > 40) {
      sb.write("Regarding your movement: Expect heavy traffic due to the rain risk. If you are taking a trotro or driving, leave home early. Avoid motorbikes if possible. ");
      sb.write("Do not forget your umbrella. ");
    } else if (isScorching) {
      sb.write("If you are walking outside, please stay hydrated and seek shade. It is not a good time for long walks. ");
    } else {
      sb.write("Road conditions should be dry and safe for commuting. ");
    }

    // 5. LIFESTYLE DECISIONS (The "Domestic" Advice)
    // We check the 'dryingCondition' variable we calculated earlier, or derive it here
    
    // A. Laundry
    if (rainProb < 30 && temp > 28) {
      sb.write("For your home tasks: It is a perfect day for laundry. Clothes will dry very fast. ");
    } else if (rainProb > 50) {
      sb.write("Avoid hanging laundry outside today. The rain might surprise you. ");
    }

    // B. Car Wash
    if (rainProb > 40) {
      sb.write("Also, save your money. Do not wash your car today, as the rain will dirty it again. ");
    } else if (rainProb < 20) {
      sb.write("It is a great day to wash your car or clean your compound. ");
    }

    // 6. AI INSIGHT SUMMARY
    if (aiAdvisoryList.isNotEmpty) {
      String tip = aiAdvisoryList[0]['message']!;
      sb.write("Finally, my summary is: $tip");
    }

    return sb.toString();
  }


  // ----------------------------------------------------------------------
  // 🛠️ HELPERS
  // ----------------------------------------------------------------------
  
  String _getTimeBasedGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 5) return "You are up early";
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }



  String _degreesToCardinal(double degrees) {
    const directions = ["North", "North East", "East", "South East", "South", "South West", "West", "North West"];
    // Logic to find the closest index to the degree
    int index = ((degrees + 22.5) % 360) ~/ 45;
    return directions[index];
  }



   void _generateAIAdvisory() {
    // SWITCH ON ROLE because we know the Helper sets "farmer"/"fisherfolk"
    switch (userRole.role) {
      
      // ======================================================
      // CASE 1: FARMER (Your Existing Logic)
      // ======================================================
      case "farmer":
        double sMoisture = soilMoisture.value;
        int rainNow = int.tryParse(rainChance.value) ?? 0;
        double wSpeed = double.tryParse(windSpeed.value) ?? 0.0;
        double temp = double.tryParse(currentTemp.value) ?? 30.0;
        double past24h = last24hRain.value; 

        int futureRisk = rainNow; 
        if (hourlyList.isNotEmpty) {
           for(int i=0; i<4 && i<hourlyList.length; i++) {
             if (hourlyList[i].weatherCode >= 51) futureRisk = 80;
           }
        }

        final context = FarmerContext(
          crop: CropType.maize, 
          stage: GrowthStage.vegetative,
          soilMoisture: sMoisture,
          currentTemp: temp,
          windSpeed: wSpeed,
          rainChanceNow: rainNow,
          rainChanceNext4Hours: futureRisk,
          past24hRain: past24h, 
          humidity: double.tryParse(humidity.value) ?? 0.0, 
        );
        debugPrint(double.tryParse(humidity.value).toString());

        aiAdvisoryList.value = _advisoryService.generateSmartAdvice(context);
        break;

      // ======================================================
      // CASE 2: FISHERFOLK
      // ====================================================== 
      case "fisherfolk":
        // 1. Parse Data
        double wave = double.tryParse(marineWaveHeight.value) ?? 0.0;
        double wind = double.tryParse(marineWindSpeed.value) ?? 0.0;
        double gusts = double.tryParse(marineGusts.value) ?? 0.0;
        double current = double.tryParse(marineCurrentSpeed.value.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
        
        // 2. GET SWELL DIRECTION (If you added it to state, use it. Otherwise default to Wind Dir) 
      double swellDir = marineSwellDir.value;

        // 3. Parse Temp
        String tempClean = marineWaterTemp.value.replaceAll(RegExp(r'[^0-9.]'), '');
        double waterTemp = double.tryParse(tempClean) ?? 26.0;

        // 4. Call Service
        aiAdvisoryList.value = _advisoryService.generateMarineAdvice(
          waveHeight: wave,
          windSpeed: wind,
          windGusts: gusts,       
          swellDirection: swellDir, // <--- FIX: Now using the variable
          currentSpeed: current, 
          visibility: marineVisibility.value,
          waterTemp: waterTemp,
          isRedFlag: isRedFlag.value,
        );
        break;
        
     // ======================================================
      // CASE 3: PUBLIC / GENERAL (REAL DATA)
      // ======================================================
      case "public":
      default:
        // 1. Parse Real Data
        int rain = int.tryParse(rainChance.value) ?? 0;
        double temp = double.tryParse(currentTemp.value.replaceAll('°', '')) ?? 30.0;
        double wind = double.tryParse(windSpeed.value) ?? 0.0;
        double hum = double.tryParse(humidity.value) ?? 0.0;
        double pastRain = last24hRain.value; 
        int uv = currentUvIndex.value; // <--- UPDATE: Using real API data

        // 2. Call The Advanced Engine
        aiAdvisoryList.value = _advisoryService.generatePublicAdvice(
          rainChance: rain,
          temp: temp,
          windSpeed: wind,
          humidity: hum,
          past24hRain: pastRain,
          uvIndex: uv,
        );
        break;
    }
  }
 


}
 