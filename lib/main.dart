import 'package:ai_wds_ghana/app/routes/app_pages.dart';
import 'package:ai_wds_ghana/app/routes/app_routes.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart'; 
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; 
import 'app/theme/app_theme.dart';
import 'firebase_options.dart'; // ← ADD THIS LINE

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ USE THE GENERATED OPTIONS
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Inject Auth Service globally
  Get.put(AuthService());
  runApp(const IWDA());
}

class IWDA extends StatelessWidget {
  const IWDA({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'IWDA Ghana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: Routes.ONBOARDING,
      getPages: AppPages.routes, 
    );
  }
}

 
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:fl_chart/fl_chart.dart'; // Ensure you add fl_chart to pubspec
// import 'dart:ui'; // For Glassmorphism

// void main() {
//   runApp(const WIDSApp());
// }

// class WIDSApp extends StatelessWidget {
//   const WIDSApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'WIDS Stakeholder',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: const Color(0xFF2E7D32), // Forest Green
//           brightness: Brightness.light,
//         ),
//         textTheme: GoogleFonts.dmSansTextTheme(),
//       ),
//       home: const HomeDashboard(),
//     );
//   }
// }

// class HomeDashboard extends StatefulWidget {
//   const HomeDashboard({super.key});

//   @override
//   State<HomeDashboard> createState() => _HomeDashboardState();
// }

// class _HomeDashboardState extends State<HomeDashboard> {
//   int _selectedForecastIndex = 0; // 0: Daily, 1: Decadal, 2: Seasonal

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F7F5), // Soft white-green bg
//       body: Stack(
//         children: [
//           // Background decorative circle
//           Positioned(
//             top: -100,
//             right: -100,
//             child: Container(
//               width: 300,
//               height: 300,
//               decoration: BoxDecoration(
//                 color: const Color(0xFF2E7D32).withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//             ),
//           ),

//           SafeArea(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(24.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // 1. HEADER
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Good Morning,",
//                             style: GoogleFonts.dmSans(
//                               fontSize: 16,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                           Text(
//                             "Kumasi, GH",
//                             style: GoogleFonts.dmSans(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                               color: const Color(0xFF1B4332),
//                             ),
//                           ),
//                         ],
//                       ),
//                       Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.05),
//                               blurRadius: 10,
//                             )
//                           ],
//                         ),
//                         child: const Icon(Icons.notifications_outlined,
//                             color: Color(0xFF2E7D32)),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 30),

//                   // 2. MAIN WEATHER CARD (Glassmorphism)
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF2E7D32), Color(0xFF40916C)],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       borderRadius: BorderRadius.circular(24),
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0xFF2E7D32).withOpacity(0.4),
//                           blurRadius: 20,
//                           offset: const Offset(0, 10),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "28°C",
//                                   style: GoogleFonts.dmSans(
//                                     fontSize: 48,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 Text(
//                                   "Partly Cloudy",
//                                   style: GoogleFonts.dmSans(
//                                     fontSize: 16,
//                                     color: Colors.white70,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const Icon(Icons.cloud, size: 64, color: Colors.white),
//                           ],
//                         ),
//                         const SizedBox(height: 20),
//                         // Advisory Pill
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 8),
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                                 color: Colors.white.withOpacity(0.3)),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: const [
//                               Icon(Icons.eco, color: Colors.white, size: 16),
//                               SizedBox(width: 8),
//                               Text(
//                                 "Ideal for fertilizer application",
//                                 style: TextStyle(color: Colors.white),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 30),

//                   // 3. FORECAST TOGGLE
//                   Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: BoxDecoration(
//                       color: Colors.grey[200],
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Row(
//                       children: [
//                         _buildTab("Daily", 0),
//                         _buildTab("10-Day", 1),
//                         _buildTab("Seasonal", 2),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   // 4. DYNAMIC CONTENT AREA
//                   AnimatedSwitcher(
//                     duration: const Duration(milliseconds: 300),
//                     child: _buildForecastContent(),
//                   ),

//                   const SizedBox(height: 30),

//                   // 5. FEEDBACK SECTION
//                   Text(
//                     "Your Feedback",
//                     style: GoogleFonts.dmSans(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: const Color(0xFF1B4332),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: Colors.grey[200]!),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFE8F5E9),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(Icons.campaign,
//                               color: Color(0xFF2E7D32)),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 "Report Conditions",
//                                 style: GoogleFonts.dmSans(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                 ),
//                               ),
//                               Text(
//                                 "Is the advisory accurate?",
//                                 style: GoogleFonts.dmSans(
//                                   color: Colors.grey[500],
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const Icon(Icons.arrow_forward_ios,
//                             size: 16, color: Colors.grey),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: NavigationBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         selectedIndex: 0,
//         destinations: const [
//           NavigationDestination(
//               icon: Icon(Icons.home_filled), label: 'Home'),
//           NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
//           NavigationDestination(
//               icon: Icon(Icons.person), label: 'Profile'),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {},
//         backgroundColor: const Color(0xFF2E7D32),
//         child: const Icon(Icons.mic, color: Colors.white), // Voice Feedback
//       ),
//     );
//   }

//   // Helper Widget for Tabs
//   Widget _buildTab(String text, int index) {
//     bool isSelected = _selectedForecastIndex == index;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _selectedForecastIndex = index),
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: isSelected ? const Color(0xFF2E7D32) : Colors.transparent,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: isSelected
//                 ? [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 4,
//                       offset: const Offset(0, 2),
//                     )
//                   ]
//                 : null,
//           ),
//           child: Text(
//             text,
//             textAlign: TextAlign.center,
//             style: GoogleFonts.dmSans(
//               fontWeight: FontWeight.w600,
//               color: isSelected ? Colors.white : Colors.grey[600],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // Dynamic Content Builder
//   Widget _buildForecastContent() {
//     if (_selectedForecastIndex == 0) {
//       // DAILY VIEW (Horizontal Scroll)
//       return SizedBox(
//         height: 120,
//         child: ListView.builder(
//           scrollDirection: Axis.horizontal,
//           itemCount: 8,
//           itemBuilder: (context, index) {
//             return Container(
//               width: 70,
//               margin: const EdgeInsets.only(right: 12),
//               padding: const EdgeInsets.symmetric(vertical: 16),
//               decoration: BoxDecoration(
//                 color: index == 0 ? const Color(0xFF1B4332) : Colors.white,
//                 borderRadius: BorderRadius.circular(30),
//                 border: Border.all(
//                   color: index == 0 ? Colors.transparent : Colors.grey[200]!,
//                 ),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "${12 + index}:00",
//                     style: TextStyle(
//                       color: index == 0 ? Colors.white70 : Colors.grey,
//                       fontSize: 12,
//                     ),
//                   ),
//                   Icon(
//                     index % 2 == 0 ? Icons.wb_sunny : Icons.cloud,
//                     color: index == 0 ? Colors.white : Colors.amber,
//                   ),
//                   Text(
//                     "${28 + index}°",
//                     style: TextStyle(
//                       color: index == 0 ? Colors.white : Colors.black,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       );
//     } else if (_selectedForecastIndex == 1) {
//       // DECADAL VIEW (10 Days)
//       return Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Column(
//           children: List.generate(3, (index) => Padding(
//             padding: const EdgeInsets.only(bottom: 16.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text("Day ${index + 1} - ${index + 3}", style: const TextStyle(fontWeight: FontWeight.bold)),
//                 Row(
//                   children: [
//                     const Icon(Icons.water_drop, size: 16, color: Colors.blue),
//                     const SizedBox(width: 4),
//                     Text("${60 - (index * 10)}% Rain"),
//                   ],
//                 ),
//                 Text("High Risk", style: TextStyle(color: Colors.red[400], fontWeight: FontWeight.bold)),
//               ],
//             ),
//           )),
//         ),
//       );
//     } else {
//       // SEASONAL VIEW
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(24),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFFF3E0), // Light Orange for Seasonal Alert
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: Colors.orange.withOpacity(0.3)),
//         ),
//         child: Column(
//           children: [
//             const Icon(Icons.calendar_today, size: 40, color: Colors.orange),
//             const SizedBox(height: 16),
//             const Text(
//               "Seasonal Outlook: Dry",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               "Expect lower than average rainfall this season. Consider drought-resistant crops.",
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.brown),
//             ),
//           ],
//         ),
//       );
//     }
//   }
// }

