import 'package:flutter/material.dart';

class HourlyItem {
  final String time;
  final String temp;
  final IconData icon;
  final int weatherCode;
  
  // --- NEW REAL DATA FIELDS ---
  final int rainChance;
  final int humidity;
  final double windSpeed;

  HourlyItem(
    this.time, 
    this.temp, 
    this.icon, 
    this.weatherCode,
    // Add to constructor (Optional parameters with defaults to avoid breaking other code immediately)
    {
      this.rainChance = 0, 
      this.humidity = 0, 
      this.windSpeed = 0.0
    }
  );
}