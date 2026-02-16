import 'package:ai_wds_ghana/app/services/auth_service.dart'; // <--- CHANGED IMPORT
import 'package:ai_wds_ghana/app/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CommunityController extends GetxController {
  final DatabaseService _dbService = DatabaseService();
  final AuthService _authService = Get.find<AuthService>(); // <--- FIND AUTH SERVICE

  // --- STATE ---
  var isLoading = true.obs;

  // SEARCH STATE (NEW)
  var isSearchActive = false.obs;
  var searchQuery = "".obs;

  // Raw data from Firestore
  var allGroups = <Map<String, dynamic>>[].obs;
  var followedGroupIds = <String>[].obs;

  // --- ROLE MANAGEMENT ---
  // Now reads directly from AuthService (Source of Truth)
  String get _userRole {
    String role = _authService.currentRole.value;
    // Fallback if role hasn't loaded yet
    return role.isEmpty ? "public" : role;
  }

  // --- COMPUTED PROPERTIES ---

  // 1. My Groups
  List<Map<String, dynamic>> get myGroups {
    return allGroups.where((g) {
      // Filter 1: Must be followed
      if (!followedGroupIds.contains(g['id'])) return false;
      // Filter 2: Search Query
      if (searchQuery.isNotEmpty) {
        String name = g['name']?.toString().toLowerCase() ?? "";
        if (!name.contains(searchQuery.value.toLowerCase())) return false;
      }
      return true;
    }).map((g) {
      var group = Map<String, dynamic>.from(g);
      group['is_followed'] = true;
      _assignUIAssets(group);
      return group;
    }).toList();
  }
  // 2. Explore
  List<Map<String, dynamic>> get recommendedGroups {
    return allGroups.where((g) {
      // Filter 1: Must NOT be followed
      if (followedGroupIds.contains(g['id'])) return false;
      // Filter 2: Search Query
      if (searchQuery.isNotEmpty) {
        String name = g['name']?.toString().toLowerCase() ?? "";
        if (!name.contains(searchQuery.value.toLowerCase())) return false;
      }
      return true;
    }).map((g) {
      var group = Map<String, dynamic>.from(g);
      group['is_followed'] = false;
      _assignUIAssets(group);
      return group;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _bindStreams();
  }

  void _bindStreams() {
    isLoading.value = true;

    // Stream 1: Groups filtered by Role (farmer vs fisherfolk)
    // Note: If role changes, we might want to re-bind, but for now this is fine onInit
    allGroups.bindStream(_dbService.getGroupsStream(_userRole));

    // Stream 2: User's personal subscriptions
    followedGroupIds.bindStream(_dbService.getUserFollowedGroups());

    ever(allGroups, (_) => isLoading.value = false);
  }

  // --- ACTIONS ---
// NEW: Search Toggle
  void toggleSearch() {
    isSearchActive.value = !isSearchActive.value;
    if (!isSearchActive.value) {
      searchQuery.value = ""; // Clear search when closing
    }
  }
  
  void toggleFollow(String groupId) async {
    bool isCurrentlyFollowing = followedGroupIds.contains(groupId);

    try {
      await _dbService.toggleGroupFollow(groupId, isCurrentlyFollowing);

      if (!isCurrentlyFollowing) {
        Get.snackbar(
          "Joined Channel",
          "You will now receive updates from this group.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar("Error", "Could not update subscription: $e");
    }
  }

  // --- UI HELPER ---
  void _assignUIAssets(Map<String, dynamic> group) {
    String type = group['type'] ?? 'social';
    String id = group['id'].toString().toLowerCase();

    if (type == 'official') {
      group['icon'] = PhosphorIcons.sealCheck(PhosphorIconsStyle.fill);
      group['color'] = Colors.blue;
    } else {
      group['icon'] = PhosphorIcons.usersThree(PhosphorIconsStyle.fill);
      group['color'] = Colors.green;
    }

    if (id.contains('marine') || id.contains('fisher')) {
      group['color'] = Colors.indigo;
      if (type != 'official') group['icon'] = PhosphorIcons.boat(PhosphorIconsStyle.fill);
    } else if (id.contains('agro') || id.contains('farmer')) {
      group['color'] = const Color(0xFF2E7D32);
      if (type != 'official') group['icon'] = PhosphorIcons.plant(PhosphorIconsStyle.fill);
    }
  }
}