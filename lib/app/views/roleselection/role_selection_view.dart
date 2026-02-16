import 'package:ai_wds_ghana/app/controllers/onboarding_controller.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart'; 

class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject the Logic
    final controller = Get.put(OnboardingController());

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Who are you?", style: GoogleFonts.dmSans(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("We personalize the weather for your needs.", style: GoogleFonts.dmSans(fontSize: 16, color: Colors.grey[600])),
              const SizedBox(height: 32),

              // LIST OF ROLES
              Expanded(
                child: ListView.separated(
                  itemCount: controller.roles.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final role = controller.roles[index];
                    
                    // OBSERVER: Rebuilds ONLY this part when selectedIndex changes
                    return Obx(() {
                      final isSelected = controller.selectedIndex.value == index;
                      
                      return GestureDetector(
                        onTap: () => controller.selectRole(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSelected ? role.backgroundColor : Colors.white,
                            border: Border.all(
                              color: isSelected ? role.color : Colors.grey.shade200,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : role.backgroundColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(role.icon, color: role.color, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(role.title, style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text(role.subtitle, style: GoogleFonts.dmSans(fontSize: 13, color: Colors.grey[600])),
                                  ],
                                ),
                              ),
                              if (isSelected) FadeIn(child: Icon(Icons.check_circle, color: role.color)),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),

              // CONTINUE BUTTON
              Obx(() => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.selectedIndex.value == -1 
                      ? null // Disable if nothing selected
                      : controller.submitRole, // Call Controller Logic
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child:  controller.isloading.value ? CircularProgressIndicator(color: Colors.white) : Text("Continue", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}