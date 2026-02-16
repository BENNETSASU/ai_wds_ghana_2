import 'package:ai_wds_ghana/app/controllers/profile_controller.dart';
import 'package:ai_wds_ghana/app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart'; 

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) { 
    final controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("My Settings", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 1. User Identity Card (Reactive)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Icon(PhosphorIcons.user(), color: AppColors.primary, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // USER NAME / EMAIL
                      Obx(() => Text(
                        controller.isAnonymous.value ? "Guest User" : controller.email.value,
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                      )),
                      // ROLE
                      Obx(() => Text(
                        controller.role.value, 
                        style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)
                      )),
                    ],
                  )
                ],
              ),
            ),
            
            // --- REGISTRATION BANNER (Only if Anonymous) ---
            Obx(() {
              if (controller.isAnonymous.value) {
                return Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), // Light Green
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(children: [
                        Icon(Icons.warning_amber_rounded, color: AppColors.primary),
                        const SizedBox(width: 10),
                        const Expanded(child: Text("You are using a temporary account. Link an email to save your data permanently."))
                      ]),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => controller.showRegisterSheet(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text("Register Official Account"),
                        ),
                      )
                    ],
                  ),
                );
              }
              return const SizedBox.shrink(); // Hide if already registered
            }),

            const SizedBox(height: 24),

            // 2. Preferences Section
            _buildSectionHeader("Preferences"),
            
            _buildSettingTile(
              icon: PhosphorIcons.translate(),
              title: "Language",
              trailing:  Text("English", style: GoogleFonts.inter(color: Colors.grey)),
              onTap: () {} // Add Language Sheet logic here later
            ),
            
            _buildSettingTile(
              icon: PhosphorIcons.briefcase(),
              title: "My Role",
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                controller.handleRoleChange(context);
              } // Prevent changing role logic for now, or add check
            ),

            const SizedBox(height: 24),

            // 3. Account Actions
            _buildSectionHeader("Account"),
            
            _buildSettingTile(
              icon: PhosphorIcons.signOut(),
              title: "Log Out",
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: controller.logout, // Connect Logout
            ),
          ],
        ),
      ),
    );
  }

  // ... (Keep your helper widgets _buildSectionHeader, _buildSettingTile, etc.)
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.grey)),
      ),
    );
  }

  Widget _buildSettingTile({required IconData icon, required String title, required Widget trailing, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}