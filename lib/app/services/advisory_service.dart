import 'package:ai_wds_ghana/app/data/model/advisory_service.dart';

class AdvisoryService {

  // =================================================================
  // 🧠 MASTER BRAIN
  // =================================================================
  List<Map<String, String>> generateSmartAdvice(FarmerContext ctx) {
    List<Map<String, String>> advice = [];

    // 1. OPERATION ENGINES (General Physics/Chemistry)
    _analyzeSprayingEfficiency(ctx, advice);
    _analyzeFertilizerEconomics(ctx, advice);
    _analyzeIrrigationNeeds(ctx, advice);

    // 2. BIOLOGICAL ENGINES (Crop Specific)
    switch (ctx.crop) {
      case CropType.maize:
        _analyzeMaize(ctx, advice);
        break;
      case CropType.rice:
        _analyzeRice(ctx, advice);
        break;
      case CropType.tomato:
      case CropType.other: // Treat veggies like tomatoes
        _analyzeVegetables(ctx, advice);
        break;
      case CropType.cashew:
        _analyzeCashew(ctx, advice);
        break;
      case CropType.cassava:
      case CropType.yam:
        _analyzeRootsAndTubers(ctx, advice);
        break;
      case CropType.cocoa:
        _analyzeCocoa(ctx, advice);
        break;
    }

    // 3. WORKER SAFETY (Human Factors)
    _analyzeWorkerSafety(ctx, advice);

    return advice;
  }

  // =================================================================
  // ⚗️ OPERATION ENGINES (Physics & Chemistry)
  // =================================================================

  void _analyzeSprayingEfficiency(FarmerContext ctx, List<Map<String, String>> list) {
    // Logic: Delta T (Droplet Survival) & Drift & Washoff
    
    // 1. WASHOFF RISK
    if (ctx.rainChanceNext4Hours > 40) {
      list.add(_card('danger', "🚫 Do Not Spray: Rain predicted within 4 hours. Expensive chemicals will wash off. Wait."));
      return; // Stop checking if washoff is certain
    }

    // 2. DRIFT RISK
    if (ctx.windSpeed > 15) {
      list.add(_card('danger', "💨 Wind Alert: Speed is ${ctx.windSpeed}km/h. Spray will drift off-target, wasting money and harming neighbors."));
      return;
    }

    // 3. VOLATILITY / EVAPORATION RISK (Delta T proxy)
    // High Temp + Low Humidity = Droplets evaporate before hitting leaf
    if (ctx.currentTemp > 30 && ctx.humidity < 50) {
      list.add(_card('warning', "🔥 High Evaporation: It is hot and dry. Fine mist sprays will evaporate before working. Use coarse nozzles or wait for evening."));
    } else if (ctx.currentTemp > 32) {
      list.add(_card('warning', "🌡️ Heat Volatility: Avoid spraying systemic pesticides now; they may vaporize in this heat."));
    } else {
      list.add(_card('success', "✅ Spraying Window: Excellent conditions. Calm winds and cool temperatures ensure good coverage."));
    }
  }

  void _analyzeFertilizerEconomics(FarmerContext ctx, List<Map<String, String>> list) {
    // Logic: Leaching vs. Root Burn vs. Uptake
    
    // 1. LEACHING (Waste)
    if (ctx.rainChanceNext4Hours > 60) {
      list.add(_card('danger', "💸 Leaching Risk: Heavy rain imminent. Do not apply fertilizer; it will wash into streams instead of feeding crops."));
      return;
    }

    // 2. ROOT BURN (Damage)
    if (ctx.soilMoisture < 0.25 && ctx.rainChanceNext4Hours < 30) {
      list.add(_card('warning', "🔥 Root Burn Risk: Soil is too dry. Granular fertilizer applied now may burn roots. Irrigate first."));
      return;
    }

    // 3. UPTAKE (Optimal)
    if (ctx.soilMoisture > 0.4 && ctx.past24hRain > 5) {
      list.add(_card('success', "🌱 Nutrient Window: Soil moisture is perfect for dissolving NPK/Urea. Apply now for maximum uptake."));
    }
  }

  void _analyzeIrrigationNeeds(FarmerContext ctx, List<Map<String, String>> list) {
    if (ctx.soilMoisture < 0.3) {
      if (ctx.rainChanceNext4Hours > 50) {
        list.add(_card('info', "☁️ Hold Irrigation: Soil is dry, but rain is coming. Delay pumping to save fuel costs."));
      } else {
        list.add(_card('danger', "🚰 Critical Water Stress: Soil is dry and no rain forecast. Irrigate immediately to prevent yield loss."));
      }
    } else if (ctx.soilMoisture > 0.8) {
        list.add(_card('warning', "🌊 Saturation Alert: Soil is waterlogged. Stop all irrigation. Check drainage channels to prevent root rot."));
    }
  }

  // =================================================================
  // 🌽 CROP SPECIFIC ENGINES (Biology)
  // =================================================================

  void _analyzeMaize(FarmerContext ctx, List<Map<String, String>> list) {
    // 1. FALL ARMYWORM (Thrives in Dry/Hot spells)
    if (ctx.past24hRain < 2 && ctx.currentTemp > 28 && ctx.humidity < 70) {
       list.add(_card('warning', "🐛 Pest Alert: Dry & Hot weather favors Fall Armyworm. Scout your field today, especially whorls."));
    }

    // 2. CRITICAL GROWTH STAGE
    if (ctx.stage == GrowthStage.flowering) { // Tasseling
      if (ctx.soilMoisture < 0.45) {
        list.add(_card('danger', "🌽 Yield Threat: Maize is tasseling. Stress now cuts yield by 50%. Prioritize water!"));
      }
    }
    
    // 3. HARVEST
    if (ctx.stage == GrowthStage.harvesting && ctx.rainChanceNext4Hours > 30) {
       list.add(_card('warning', "Aflatoxin Risk: Rain expected. Do not leave harvested maize on the ground exposed."));
    }
  }

  void _analyzeRice(FarmerContext ctx, List<Map<String, String>> list) {
    // 1. BLAST DISEASE (High Humidity + Cloud Cover)
    if (ctx.humidity > 85 && ctx.currentTemp < 28) {
      list.add(_card('danger', "🍄 Rice Blast Alert: Cool, cloudy, and humid. High risk of fungal blast. Check leaves for lesions."));
    }

    // 2. WATER MANAGEMENT
    if (ctx.stage == GrowthStage.vegetative && ctx.past24hRain > 20) {
      list.add(_card('info', "💧 Bund Check: Heavy rains detected. Inspect bunds to retain water but prevent overflow."));
    }
  }

  void _analyzeVegetables(FarmerContext ctx, List<Map<String, String>> list) {
    // Tomatoes, Peppers, Garden Eggs
    
    // 1. BLIGHT (The Vegetable Killer)
    // Late Blight loves cool + wet. Early Blight loves alternating wet/dry.
    if (ctx.humidity > 90 && ctx.currentTemp < 25) {
       list.add(_card('danger', "🍅 Late Blight Warning: Conditions are perfect for blight. Apply protective fungicide if not done recently."));
    }

    // 2. BLOSSOM END ROT (Calcium transport issue due to uneven watering)
    if (ctx.soilMoisture < 0.3 && ctx.currentTemp > 32) {
       list.add(_card('warning', "🥀 Blossom End Rot: Heat + uneven watering stops Calcium. Irrigate consistently to save fruits."));
    }
  }

  void _analyzeCashew(FarmerContext ctx, List<Map<String, String>> list) {
    // 1. FLOWERING SENSITIVITY (Rain ruins pollination & causes mold)
    if (ctx.stage == GrowthStage.flowering) {
      if (ctx.rainChanceNext4Hours > 40) {
        list.add(_card('danger', "🌸 Flower Rot Risk: Rain on flowers causes Anthracnose and poor nut set. Prepare post-rain fungicide if possible."));
      } else if (ctx.currentTemp < 20) {
        list.add(_card('warning', "📉 Low Pollination: Temps are too cool for bees. Expect lower fruit set today."));
      }
    }
  }

  void _analyzeRootsAndTubers(FarmerContext ctx, List<Map<String, String>> list) {
    // Cassava, Yam
    
    // 1. ROOT ROT (The main enemy)
    if (ctx.soilMoisture > 0.9) {
      list.add(_card('danger', "🍠 Root Rot Alert: Soil is saturated. Ensure mounds are high and drains are open. Standing water kills tubers."));
    }
    
    // 2. HARVESTING DIFFICULTY
    if (ctx.stage == GrowthStage.harvesting && ctx.soilMoisture < 0.15) {
      list.add(_card('info', "Hard Soil: It is very dry. Harvesting tubers today may cause breakage. Water lightly 24h before harvest if possible."));
    }
  }

  void _analyzeCocoa(FarmerContext ctx, List<Map<String, String>> list) {
    // 1. BLACK POD (Phytophthora) - Cool & Wet
    if (ctx.currentTemp < 25 && ctx.humidity > 90) {
      list.add(_card('danger', "🍄 Black Pod Alert: Very high humidity detected. Inspect pods. Remove infected pods immediately to stop spread."));
    }

    // 2. MIRIDS (Akate) - Prefer cooler, broken shade
    if (ctx.stage == GrowthStage.vegetative && ctx.currentTemp > 25 && ctx.currentTemp < 30) {
       list.add(_card('info', "🐞 Pest Watch: Weather is favorable for Mirids. Check young shoots for damage."));
    }
    
    // 3. DRYING
    if (ctx.rainChanceNow > 30) {
       list.add(_card('warning', "☔ Drying Alert: Rain risk. Cover cocoa beans immediately to prevent mold growth."));
    }
  }

  // =================================================================
  // 👷 SAFETY ENGINE
  // =================================================================
  void _analyzeWorkerSafety(FarmerContext ctx, List<Map<String, String>> list) {
    // Heat Index rough approximation
    if (ctx.currentTemp > 33 && ctx.humidity > 60) {
      list.add(_card('danger', "🚑 Heat Stroke Risk: 'Feels Like' temperature is dangerous. Mandatory water breaks every 30 mins."));
    } else if (ctx.rainChanceNow > 80 && ctx.windSpeed > 30) {
      list.add(_card('danger', "⚡ Storm Safety: High winds and lightning risk. Leave the field and seek shelter."));
    }
  }

  // Helper
  Map<String, String> _card(String type, String msg) {
    return {'type': type, 'message': msg};
  }
// =================================================================
  // 🌊 MARINE INTELLIGENCE ENGINE
  // =================================================================
  List<Map<String, String>> generateMarineAdvice({
    required double waveHeight,
    required double windSpeed,
    required double windGusts,      // NEW: Critical for capsizing
    required double swellDirection, // NEW: Critical for beach landing
    required double currentSpeed,   // NEW: Critical for fuel/nets
    required String visibility,
    required double waterTemp,
    required bool isRedFlag,
  }) {
    List<Map<String, String>> advice = [];

    // 1. SAFETY ENGINE (Launch & Landing Physics)
    if (isRedFlag) {
      advice.add(_card('danger', "⛔ RED FLAG: Do not launch. Waves ($waveHeight m) and Wind ($windSpeed kn) exceed safe limits for all canoes."));
    } 
    // Shore Break Logic: South/South-East swells hit Ghana directly
    else if (swellDirection >= 150 && swellDirection <= 210 && waveHeight > 1.6) {
      advice.add(_card('danger', "🌊 Killer Waves: Swell is hitting the beach directly. Launching and landing will be extremely dangerous due to heavy surf."));
    }
    // Gust Logic: Sudden wind is worse than steady wind
    else if (windGusts > (windSpeed + 10)) {
      advice.add(_card('warning', "💨 Gust Alert: Average wind is okay, but sudden gusts of ${windGusts.toInt()} knots detected. Risk of canoe instability."));
    } 
    else {
      advice.add(_card('success', "✅ Green Flag: Sea conditions are stable. Safe for launching."));
    }

    // 2. FUEL & OPERATIONS ENGINE (Economics)
    // Strong currents drag nets and burn fuel
    if (currentSpeed > 0.5) {
      advice.add(_card('warning', "⛽ Fuel Watch: Strong ocean currents ($currentSpeed m/s). Travel will be slower and consume more premix fuel."));
    }
    
    // Visibility
    if (visibility == "Low" || visibility == "Medium") {
      advice.add(_card('warning', "📯 Fog Alert: Visibility is poor. Stay close to shore or carry a whistle/horn to signal other boats."));
    }

    // 3. BIOLOGICAL ENGINE (Fish Behavior)
    _analyzeFishBehavior(waterTemp, advice);

    return advice;
  }

  void _analyzeFishBehavior(double temp, List<Map<String, String>> list) {
    // Sardinella / Herring (Upwelling Species) - Prefer Cooler Water
    if (temp >= 23 && temp <= 26) {
      list.add(_card('success', "🐟 Upwelling Zone: Water temp ($temp°C) is perfect for Sardinella and Anchovies. Expect shoals near the surface."));
    } 
    // Tuna / Billfish - Prefer Warmer Water
    else if (temp > 27) {
      list.add(_card('info', "🎣 Warm Water: Surface is warm ($temp°C). Sardinella may dive deep. Good conditions for Tuna or surface trolling."));
    } 
    // Too Cold (Rare in Ghana, but possible)
    else if (temp < 22) {
      list.add(_card('warning', "❄️ Cold Shock: Water is unusually cold. Fish metabolism slows down; they may not bite active bait."));
    }
  }



 // =================================================================
  // 🏙️ GENERAL PUBLIC INTELLIGENCE ENGINE
  // =================================================================
  List<Map<String, String>> generatePublicAdvice({
    required int rainChance,
    required double temp,
    required double windSpeed,
    required double humidity,
    required double past24hRain,
    required int uvIndex,
  }) {
    List<Map<String, String>> advice = [];

    // 1. URBAN SAFETY & COMMUTE (Floods & Traffic)
    _analyzeUrbanSafety(rainChance, past24hRain, advice);

    // 2. HEALTH & COMFORT (Heat, Dust, UV)
    _analyzePublicHealth(temp, humidity, windSpeed, uvIndex, advice);

    // 3. PLANNING (General Outlook)
    _analyzeGeneralOutlook(rainChance, temp, advice);

    return advice;
  }

  // --- SUB-ENGINES ---

  void _analyzeUrbanSafety(int rain, double pastRain, List<Map<String, String>> list) {
     // 1. FLOOD RISK (The "Accra Logic": Saturated ground + New Rain = Disaster)
     if (rain > 60 && pastRain > 25.0) {
       list.add(_card('danger', "🌊 Flood Warning: Ground is saturated from yesterday ($pastRain mm). Heavy rain today creates a high risk of flash floods. Avoid low-lying roads."));
     } 
     // 2. TRAFFIC ALERT
     else if (rain > 50) {
       list.add(_card('warning', "🚗 Commute Alert: High chance of rain. Expect heavy traffic congestion. Leave home 30 mins early if possible."));
     }
  }

  void _analyzePublicHealth(double temp, double humidity, double wind, int uv, List<Map<String, String>> list) {
    // 1. HEAT STRESS
    if (temp > 34) {
      list.add(_card('danger', "🌡️ Extreme Heat: Temperature is $temp°C. Risk of heat exhaustion is high. Stay hydrated and avoid walking in direct sun at noon."));
    }

    // 2. HARMATTAN / DUST (High Wind + Low Humidity)
    if (wind > 20 && humidity < 40) {
      list.add(_card('warning', "😷 Dust Haze: Dry, windy conditions detected. Air quality may be poor. Wear a mask if you have asthma or allergies."));
    }

    // 3. UV RADIATION
    if (uv > 8 && temp > 28 && humidity < 80) { // High UV usually happens when not cloudy
       list.add(_card('warning', "☀️ High UV Index: Sun intensity is strong. Wear sunscreen or protective clothing if you are outside for more than 30 mins."));
    }
  }

  void _analyzeGeneralOutlook(int rain, double temp, List<Map<String, String>> list) {
    // 1. PERFECT EVENING
    if (rain < 10 && temp < 29 && temp > 22) {
       list.add(_card('success', "✨ Great Weather: Conditions are mild and dry. It is a perfect time for outdoor events, exercise, or evening walks."));
    }
    
    // 2. PREPARE FOR RAIN
    if (rain > 70) {
       list.add(_card('info', "☂️ Umbrella Check: Rain is almost certain. Do not leave home without your umbrella or raincoat."));
    }
  }

 // =================================================================
  // 🏙️ ADVANCED LIFESTYLE ENGINE (Fixed with Descriptions)
  // =================================================================
  List<Map<String, dynamic>> generateLifestyleAdvice({
    required int rainChance,
    required double temp,
    required double humidity,
    required double windSpeed,
    required int uvIndex,
  }) {
    List<Map<String, dynamic>> tips = [];

    // 1. LAUNDRY (Drying Index)
    if (rainChance < 20 && (temp > 28 || windSpeed > 10)) {
      tips.add({
        "icon": "👕", 
        "title": "Laundry", 
        "status": "Perfect", 
        "color": "green",
        "desc": "Heat and wind will dry clothes very quickly today." // <--- Added
      });
    } else if (rainChance > 50) {
      tips.add({
        "icon": "👕", 
        "title": "Laundry", 
        "status": "Bad Idea", 
        "color": "red",
        "desc": "High chance of rain. Keep your laundry indoors."
      });
    } else {
      tips.add({
        "icon": "👕", 
        "title": "Laundry", 
        "status": "Slow Dry", 
        "color": "orange",
        "desc": "It is humid or cloudy. Clothes may take all day to dry."
      });
    }

    // 2. CAR WASH (Economy)
    if (rainChance > 40) {
      tips.add({
        "icon": "🚗", 
        "title": "Car Wash", 
        "status": "Don't Bother", 
        "color": "red",
        "desc": "Rain is coming soon. Mud will splash on your clean car."
      });
    } else {
      tips.add({
        "icon": "🚗", 
        "title": "Car Wash", 
        "status": "Go Ahead", 
        "color": "green",
        "desc": "Conditions are dry. Your car will stay shiny for a while."
      });
    }

    // 3. MOSQUITO ACTIVITY (Biological)
    if (temp >= 25 && temp <= 30 && humidity > 60) {
      tips.add({
        "icon": "🦟", 
        "title": "Mosquito", 
        "status": "High Risk", 
        "color": "red",
        "desc": "Warm and humid weather makes mosquitoes very active. Use repellent."
      });
    } else {
      tips.add({
        "icon": "🦟", 
        "title": "Mosquito", 
        "status": "Low Risk", 
        "color": "green",
        "desc": "Conditions are not ideal for intense mosquito activity."
      });
    }

    // 4. OUTDOOR / CONSTRUCTION
    if (rainChance > 60 || uvIndex > 8) {
      tips.add({
        "icon": "🚧", 
        "title": "Work/Site", 
        "status": "Unsafe", 
        "color": "red",
        "desc": "Heavy rain or extreme UV radiation makes outdoor work dangerous."
      });
    } else if (temp > 33) {
      tips.add({
        "icon": "🚧", 
        "title": "Work/Site", 
        "status": "Heat Risk", 
        "color": "orange",
        "desc": "High heat stress. Take frequent water breaks if working outside."
      });
    } else {
      tips.add({
        "icon": "🚧", 
        "title": "Work/Site", 
        "status": "Safe", 
        "color": "green",
        "desc": "Weather is calm and favorable for outdoor labor."
      });
    }

    // 5. HAIRSTYLE (Frizz Index)
    if (humidity > 70) {
      tips.add({
        "icon": "💇‍♀️", 
        "title": "Hair Frizz", 
        "status": "High", 
        "color": "orange",
        "desc": "Moist air will cause frizz. Protective styles are recommended."
      });
    } else {
      tips.add({
        "icon": "💇‍♀️", 
        "title": "Hair Frizz", 
        "status": "Low", 
        "color": "green",
        "desc": "Dry air will help hold your hairstyle in place."
      });
    }

    return tips;
  }


}