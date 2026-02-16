import 'package:ai_wds_ghana/app/data/model/role_model.dart';
import 'package:ai_wds_ghana/app/services/auth_service.dart';
import 'package:ai_wds_ghana/app/views/roleselection/role_selection_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart'; 

class OnboardingController extends GetxController {
// --- LANGUAGE STATE ---
  var currentLanguage = 'English'.obs;
  var currentFlag = '🇬🇧'.obs;
 var  isloading = false.obs;

  final List<Map<String, String>> languages = [
    {'name': 'English', 'code': 'en', 'flag': '🇬🇧'},
    {'name': 'Twi', 'code': 'tw', 'flag': '🇬🇭'},
    {'name': 'French', 'code': 'fr', 'flag': '🇫🇷'},
    {'name': 'Ga', 'code': 'ga', 'flag': '🇬🇭'},
    {'name': 'Ewe', 'code': 'ee', 'flag': '🇬🇭'},
  ];

  // OBSERVABLE: Tracks which card is selected (-1 means none)
  var selectedIndex = (-1).obs;

  // DATA: The Roles
  final List<RoleModel> roles = [
    RoleModel(
      title: "Farmer",
      subtitle: "Rainfall, planting dates & pest alerts.",
      icon: PhosphorIcons.plant(PhosphorIconsStyle.fill),
      color: const Color(0xFF2E7D32),
      backgroundColor: const Color(0xFFE8F5E9),
      role: "farmer",
    ),
    RoleModel(
      title: "Fisherfolk",
      subtitle: "Wave height, wind speed & safe launch.",
      icon: PhosphorIcons.boat(PhosphorIconsStyle.fill),
      color: const Color(0xFF1565C0),
      backgroundColor: const Color(0xFFE3F2FD),
      role: "fisherfolk",
    ),
    RoleModel(
      title: "Public",
      subtitle: "Daily forecasts, floods & lifestyle.",
      icon: PhosphorIcons.users(PhosphorIconsStyle.fill),
      color: const Color(0xFFE65100),
      backgroundColor: const Color(0xFFFFF3E0),
      role: "public",
    ),
  ];

// --- ACTIONS ---

  void changeLanguage(Map<String, String> lang) {
    currentLanguage.value = lang['name']!;
    currentFlag.value = lang['flag']!;
    Get.back(); // Close the bottom sheet
    
    // In a real app, integrate localization here:
    Get.updateLocale(Locale(lang['code']!));
  }
  
  // LOGIC: Update selection
  void selectRole(int index) {
    selectedIndex.value = index;
  }
 
  

  // REPLACE THE submitRole FUNCTION WITH THIS:
  Future<void> submitRole() async {
    isloading.value = true;
    if (selectedIndex.value == -1) return;
    
    // 1. Get the selected role (e.g. Farmer)
    final selectedRole = roles[selectedIndex.value];
    
    // 2. Get the current User ID
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // Safety check

    try {
      // 3. SAVE TO DATABASE
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'role': selectedRole.title.toLowerCase(), // e.g. "farmer"
        'language': currentLanguage.value, // e.g. "English"
        'created_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
  isloading.value = false;
      // 4. GO TO HOME (Pass the role title as a String)
      Get.offAllNamed('/home', arguments: selectedRole.title.toLowerCase()); 

    } catch (e) {
      isloading.value = false;
      Get.snackbar("Error", "Could not save your choice. Check internet.");
    }
  }
// NEW: The "Traffic Cop" Function
  Future<void> handleGetStarted() async {
    // 1. Show a loading indicator (optional, you can add a boolean observable for this)
    // For now, we rely on the speed of Firestore or show a quick snackbar if needed.
    
    // 2. Check the Database
    // We assume you kept the AuthService update from the previous step.
    // If not, simply call the logic here.
    final authService = Get.find<AuthService>(); 
    String? savedRole = await authService.getUserRoleFromDb();

    if (savedRole != null) {
      // 3A. RETURNING USER -> Go straight to Home
      Get.offAllNamed('/home', arguments: savedRole);
    } else {
      // 3B. NEW USER -> Go to Role Selection
      Get.to(() => const RoleSelectionView());
    }
  }


} 