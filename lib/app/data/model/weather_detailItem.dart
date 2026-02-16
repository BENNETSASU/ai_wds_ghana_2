// --- SIMPLE MODELS FOR UI ---
import 'package:flutter/material.dart';

class WeatherDetailItem {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  WeatherDetailItem(this.title, this.value, this.unit, this.icon, this.color);
}