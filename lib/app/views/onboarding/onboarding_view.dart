// lib/app/modules/onboarding/views/onboarding_view.dart

import 'package:ai_wds_ghana/app/controllers/onboarding_controller.dart';
import 'package:ai_wds_ghana/app/views/roleselection/role_selection_view.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart'; 

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());

    return Scaffold(
      body: Stack(
        children: [
          // 1. Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/nature_background.png"),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
              ),
            ),
          ),

          // 2. LANGUAGE SELECTOR (Updated to Bottom Sheet Trigger)
          Positioned(
            top: 60,
            right: 24,
            child: FadeInDown(
              child: GestureDetector(
                onTap: () => _showLanguageSheet(context, controller),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2), // Glassmorphism
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white30),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                    ],
                  ),
                  child: Row(
                    children: [
                      Obx(() => Text(controller.currentFlag.value, style: const TextStyle(fontSize: 16))),
                      const SizedBox(width: 8),
                      Obx(() => Text(
                        controller.currentLanguage.value,
                        style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold),
                      )),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  
                  // GMet Badge
                  FadeInUp(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_circle, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Text("Official GMet Partner", style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Dynamic Title based on selection (Mock logic)
                  Obx(() => FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    key: ValueKey(controller.currentLanguage.value), // Animates on change
                    child: Text(
                      controller.currentLanguage.value == 'Twi' 
                          ? "Wiem Tebea Ho Nsɛm\nMa Wo Asetena." 
                          : "Weather Intelligence\nFor Your Livelihood.",
                      style: GoogleFonts.dmSans(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  )),
                  
                  const SizedBox(height: 16),
                  
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      "Accurate forecasts for farmers, fisherfolk, and the public. Powered by AI.",
                      style: GoogleFonts.dmSans(fontSize: 16, color: Colors.white70, height: 1.5),
                    ),
                  ),

                  const SizedBox(height: 40),

                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.handleGetStarted,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text("Get Started", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- THE BOTTOM SHEET METHOD ---
  void _showLanguageSheet(BuildContext context, OnboardingController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Select Language",
                style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              
              // Language List
              ...controller.languages.map((lang) {
                return Obx(() {
                  final isSelected = controller.currentLanguage.value == lang['name'];
                  return ListTile(
                    onTap: () => controller.changeLanguage(lang),
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: Text(lang['flag']!, style: const TextStyle(fontSize: 20)),
                    ),
                    title: Text(
                      lang['name']!,
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? const Color(0xFF2E7D32) : Colors.black87,
                      ),
                    ),
                    trailing: isSelected 
                        ? const Icon(Icons.check_circle, color: Color(0xFF2E7D32)) 
                        : null,
                  );
                });
              }),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}