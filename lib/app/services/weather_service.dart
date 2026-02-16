import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  // We use the Open-Meteo API (ECMWF Model for accuracy)
  // We request: Current temp, rain, wind. Hourly soil moisture. Daily rain sum.
  static const String _baseUrl = "https://api.open-meteo.com/v1/forecast"; 
  final String _marineUrl = "https://marine-api.open-meteo.com/v1/marine"; 

 Future<Map<String, dynamic>> fetchFarmerWeatherData(double lat, double lng) async {
    // ADDED: "&past_days=7" to get last week's history
    // final url = Uri.parse(
    //   "$_baseUrl?latitude=$lat&longitude=$lng"
    //   "&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,precipitation"
    //   "&hourly=temperature_2m,weather_code,soil_moisture_0_to_1cm,wind_speed_10m,precipitation_probability"
    //   "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,et0_fao_evapotranspiration,sunrise,sunset"
    //   "&timezone=auto"
    //   "&past_days=7"  
    //   "&forecast_days=14"
    // );

final url = Uri.parse(
      "$_baseUrl?latitude=$lat&longitude=$lng"
      "&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,precipitation,soil_moisture_0_to_1cm"
      "&hourly=temperature_2m,weather_code,soil_moisture_0_to_1cm,wind_speed_10m,precipitation_probability"
      "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,et0_fao_evapotranspiration,sunrise,sunset"
      "&timezone=auto"
      "&past_days=7"
      "&forecast_days=14"
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }


 
  Future<List<dynamic>> searchCities(String query) async {
    if (query.length < 3) return []; 

    // ADDED: "&country_code=GH" to the end
    final url = Uri.parse(
      "https://geocoding-api.open-meteo.com/v1/search?name=$query&count=5&language=en&format=json&country_code=GH"
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['results'] ?? [];
      }
    } catch (e) {
      print("Search error: $e");
    }
    return [];
  }


// ==========================MARINE DATA================================================================

// --- GHANA COASTLINE GEOMETRY ---
  // Key points defining the curve of Ghana's coast (Longitude, Latitude)
  // Ordered from West (Ivory Coast border) to East (Togo border)
  final List<List<double>> _ghanaCoastline = [
    [-3.10, 5.11], // Half Assini (West Border)
    [-2.50, 4.95], // Axim area
    [-2.09, 4.75], // Cape Three Points (Southernmost tip)
    [-1.75, 4.88], // Takoradi
    [-1.25, 5.10], // Cape Coast
    [-0.20, 5.55], // Accra
    [0.00, 5.65],  // Tema
    [0.65, 5.78],  // Ada
    [1.10, 6.10],  // Aflao (East Border)
  ];

  Map<String, double> _getOffshoreTarget(double userLat, double userLng) {
    // 1. Clamp Longitude to Ghana's width (don't go beyond borders)
    double lng = userLng.clamp(-3.10, 1.10);

    // 2. Find the two coastline points surrounding this longitude
    // We linearly interpolate between them to find the exact coast latitude.
    double coastLat = 5.0; // Default fallback

    for (int i = 0; i < _ghanaCoastline.length - 1; i++) {
      double p1Lng = _ghanaCoastline[i][0];
      double p1Lat = _ghanaCoastline[i][1];
      double p2Lng = _ghanaCoastline[i+1][0];
      double p2Lat = _ghanaCoastline[i+1][1];

      if (lng >= p1Lng && lng <= p2Lng) {
        // Linear Interpolation Formula:
        // y = y1 + (x - x1) * (y2 - y1) / (x2 - x1)
        double slope = (p2Lat - p1Lat) / (p2Lng - p1Lng);
        coastLat = p1Lat + (lng - p1Lng) * slope;
        break;
      }
    }

    // 3. Project 6km South (Offshore)
    // 1 degree latitude ~= 111km.
    // 6km / 111km ~= 0.054 degrees.
    // We use 0.06 to be safe (approx 6.6km deep).
    double offshoreLat = coastLat - 0.06;

    return {'lat': offshoreLat, 'lng': lng};
  }


 Future<Map<String, dynamic>> fetchMarineWeatherData(double lat, double lng) async {
    try {
      // 1. CALCULATE DYNAMIC OFFSHORE LOCATION
      final target = _getOffshoreTarget(lat, lng);
      double marineLat = target['lat']!;
      double marineLng = target['lng']!;

      debugPrint("📍 User: $lat, $lng | 🌊 Marine Target: $marineLat, $marineLng");

      // 2. BUILD QUERY (Updated for Safety)
      String marineQuery =
          "$_marineUrl?latitude=$marineLat&longitude=$marineLng"
          "&hourly=wave_height,swell_wave_period,swell_wave_direction,ocean_current_velocity,sea_surface_temperature,sea_level_height_msl"
          "&timezone=auto"
          "&forecast_days=3"; // Ensure we get 3 days for the planner

      // 3. UPDATE WIND QUERY (Added Gusts)
      String windQuery =
          "$_baseUrl?latitude=$lat&longitude=$lng"
          "&current=wind_speed_10m,wind_direction_10m,wind_gusts_10m" // <--- ADDED GUSTS
          "&hourly=visibility,wind_speed_10m,wind_gusts_10m,wind_direction_10m" // <--- ADDED GUSTS & DIR
          "&timezone=auto"
          "&forecast_days=3";

      final responses = await Future.wait([
        http.get(Uri.parse(marineQuery)),
        http.get(Uri.parse(windQuery)),
      ]);

      if (responses[0].statusCode == 200 && responses[1].statusCode == 200) {
        final marineData = json.decode(responses[0].body);
        final windData = json.decode(responses[1].body);

        // 4. SAFE DATA EXTRACTION
        // Note: Marine API does not usually have a "current" block, so we use hourly[0]
        // But since we are NOT using past_days, index 0 is "Now".
        var hWaves = marineData['hourly']['wave_height'] ?? [];
        var hSwell = marineData['hourly']['swell_wave_period'] ?? [];
        var hSwellDir = marineData['hourly']['swell_wave_direction'] ?? []; // NEW
        var hCurrent = marineData['hourly']['ocean_current_velocity'] ?? [];
        var hSST = marineData['hourly']['sea_surface_temperature'] ?? [];
        
        var hWind = windData['hourly']['wind_speed_10m'] ?? [];
        var hGusts = windData['hourly']['wind_gusts_10m'] ?? []; // NEW
        var hWindDir = windData['hourly']['wind_direction_10m'] ?? []; // NEW
        var hTide = marineData['hourly']['sea_level_height_msl'] ?? [];
        var hVis = windData['hourly']['visibility'] ?? [];

        return {
          // Current Snapshot (Index 0)
          'current_wave_height': hWaves.isNotEmpty ? (hWaves[0] as num).toDouble() : 0.0,
          'current_swell_period': hSwell.isNotEmpty ? (hSwell[0] as num).toDouble() : 0.0,
          'current_swell_dir': hSwellDir.isNotEmpty ? (hSwellDir[0] as num).toDouble() : 0.0, // NEW
          'current_water_temp': hSST.isNotEmpty ? (hSST[0] as num).toDouble() : 26.0,
          'current_ocean_current': hCurrent.isNotEmpty ? (hCurrent[0] as num).toDouble() : 0.0,

          // Wind (From Standard API Current Block)
          'current_wind_speed': windData['current']['wind_speed_10m'] ?? 0.0,
          'current_wind_dir': windData['current']['wind_direction_10m'] ?? 0,
          'current_gusts': windData['current']['wind_gusts_10m'] ?? 0.0, // NEW

          // Forecast Lists (For Charts/Planner)
          'hourly_wave': hWaves,
          'hourly_wind': hWind,
          'hourly_gusts': hGusts, // NEW
          'hourly_wind_dir': hWindDir, // NEW
          'hourly_tide': hTide,
          'hourly_time': marineData['hourly']['time'] ?? [],
          'hourly_vis': hVis,
        };
      } else {
        debugPrint("❌ API Error: ${responses[0].statusCode}");
        return {};
      }
    } catch (e) {
      debugPrint("❌ Marine Exception: $e");
      return {};
    }
  }


// Add this new method
  Future<Map<String, dynamic>> fetchSeasonalForecast(double lat, double lng) async {
    final url = Uri.parse(
      "https://seasonal-api.open-meteo.com/v1/seasonal?latitude=$lat&longitude=$lng"
      "&daily=temperature_2m_max,precipitation_sum"
      "&timezone=auto"
      "&forecast_days=180" // 6 Months ahead
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint("Seasonal API Error: ${response.statusCode}");
        return {};
      }
    } catch (e) {
      debugPrint("Seasonal Exception: $e");
      return {};
    }
  }

 // 🏙️ SPECIFIC CALL FOR PUBLIC / GENERAL USERS
  // Includes UV Index, Apparent Temp, and Past Day for Flood Logic
  Future<Map<String, dynamic>> fetchGeneralWeatherData(double lat, double lng) async {
    final url = Uri.parse(
      "$_baseUrl?latitude=$lat&longitude=$lng"
      "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,precipitation" 
      "&hourly=temperature_2m,weather_code,wind_speed_10m,precipitation_probability,relative_humidity_2m"
      "&daily=weather_code,temperature_2m_max,temperature_2m_min,apparent_temperature_max,precipitation_sum,precipitation_probability_max,uv_index_max,sunrise,sunset" 
      "&timezone=auto"
      "&past_days=1" // CRITICAL: Needed to calculate soil saturation / flood risk from yesterday
      "&forecast_days=7"
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint("❌ Public API Error: ${response.statusCode}");
        return {};
      }
    } catch (e) {
      debugPrint("❌ Public API Exception: $e");
      return {};
    }
  }
}