import 'package:flutter/material.dart';

class DailyItem {
  final String day;
  final String min;
  final String max;
  final IconData icon;
  final int weatherCode; // <--- ADD THIS FIELD

  DailyItem(this.day, this.min, this.max, this.icon, this.weatherCode); // <--- UPDATE CONSTRUCTOR
}