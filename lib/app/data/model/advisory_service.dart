enum CropType { cocoa, maize, rice, cashew, tomato, cassava, yam, other }
enum GrowthStage { seedling, vegetative, flowering, fruiting, harvesting }

class FarmerContext {
  final CropType crop;
  final GrowthStage stage;
  final double soilMoisture; // 0.0 to 1.0
  final double currentTemp;
  final double humidity; // NEW: Critical for disease
  final double windSpeed;
  final int rainChanceNow;
  final int rainChanceNext4Hours;
  final double past24hRain;

  FarmerContext({
    required this.crop,
    required this.stage,
    required this.soilMoisture,
    required this.currentTemp,
    required this.humidity, // Ensure you pass this from controller
    required this.windSpeed,
    required this.rainChanceNow,
    required this.rainChanceNext4Hours,
    required this.past24hRain,
  });
}