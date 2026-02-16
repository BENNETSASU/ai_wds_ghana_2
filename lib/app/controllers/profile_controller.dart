import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <--- NEW IMPORT
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  // UI State
  var isAnonymous = true.obs;
  var email = "".obs;
  var role = "Loading...".obs;
  var isLoading = false.obs;

  // Text Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _refreshProfile();
    ever(_auth.currentUser, (_) => _refreshProfile());
    // Also listen to role changes specifically so the UI updates instantly
    ever(_auth.currentRole, (_) => role.value = _auth.currentRole.value.toUpperCase());
  }

  void _refreshProfile() {
    isAnonymous.value = _auth.isAnonymous;
    email.value = _auth.userEmail;
    role.value = _auth.currentRole.value.toUpperCase();
  }

  // =======================================================================
  // ROLE CHANGE LOGIC (NEW)
  // =======================================================================

  void handleRoleChange(BuildContext context) {
    // 1. CHECK RESTRICTION
    if (isAnonymous.value) {
      Get.snackbar(
        "Access Restricted", 
        "You must register an account to switch roles.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM
      );
      showRegisterSheet(context);
      return;
    }

    // 2. SHOW SELECTION MENU (If Registered)
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Switch Role", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildRoleOption("Farmer"),
            _buildRoleOption("Fisherfolk"),
            _buildRoleOption("Public"),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleOption(String option) {
    return ListTile(
      title: Text(option),
      trailing: role.value.toUpperCase() == option.toUpperCase() 
          ? const Icon(Icons.check_circle, color: Color(0xFF075E54)) 
          : null,
      onTap: () {
        Get.back(); // Close sheet
        _updateRoleInDb(option);
      },
    );
  }

   Future<void> _updateRoleInDb(String newRole) async {
    try {
      String uid = _auth.userId;
      
      // 1. Update Database
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'role': newRole.toLowerCase(), // Ensure lowercase for DB consistency
      });
      
      // 2. Update Local Controller State (Optional, since we navigate away anyway)
      role.value = newRole.toUpperCase(); 
     _auth.currentRole.value = newRole.toLowerCase();
      Get.snackbar(
        "Success", 
        "Role switched to $newRole", 
        backgroundColor: Colors.green, 
        colorText: Colors.white
      );
      
      // 3. FORCE RESTART HOME
      // We pass the new role as an argument so HomeController knows what to load immediately
      // without waiting for an async DB fetch.

      Get.offAllNamed('/onboarding', arguments: newRole.toLowerCase());

    } catch (e) {
      Get.snackbar("Error", "Could not update role");
    }
  }

  // =======================================================================
  // EXISTING REGISTRATION LOGIC
  // =======================================================================

  void showRegisterSheet(BuildContext context) { 
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Create Official Account", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Save your progress and change roles freely.", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            
            SizedBox(
              width: double.infinity,
              child: Obx(() => ElevatedButton(
                onPressed: isLoading.value ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E54),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isLoading.value 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Complete Registration"),
              )),
            )
          ],
        ),
      ),
      isScrollControlled: true, 
    );
  }

  Future<void> _register() async {
    // ... (Keep your existing _register code)
    if (emailController.text.isEmpty || passwordController.text.isEmpty) return;

    isLoading.value = true;
    String? error = await _auth.registerPermanentAccount(emailController.text.trim(), passwordController.text.trim());
    isLoading.value = false;

    if (error == null) {
      Get.back();
      Get.snackbar("Success", "Account Registered!", backgroundColor: Colors.green, colorText: Colors.white);
    } else {
      Get.snackbar("Registration Failed", error, backgroundColor: Colors.red, colorText: Colors.white);
    }
  }


  void logout() {
    Get.defaultDialog(
      title: "Log Out",
      middleText: "Are you sure? ${isAnonymous.value ? "\n\nWARNING: You are a Guest. You will lose your data if you log out before registering." : ""}",
      textConfirm: "Log Out",
      textCancel: "Cancel",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        _auth.logout();
      }
    );
  }
}