import 'package:ai_wds_ghana/app/controllers/home_controller.dart';
import 'package:ai_wds_ghana/app/views/community/community_view.dart';
import 'package:ai_wds_ghana/app/views/farmer/farmer_dashboard_widget.dart';
import 'package:ai_wds_ghana/app/views/fisher/fisher_dashboard_widget.dart';
import 'package:ai_wds_ghana/app/views/profile/profile_view.dart';
import 'package:ai_wds_ghana/app/views/public/public_dashboard_widget.dart';
import 'package:ai_wds_ghana/app/views/map/role_based_map_view.dart';
import 'package:ai_wds_ghana/app/views/widgets/auto_scrolling_Ai_Card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart'; 

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      
      

      // ===============================================
      // 1. FLOATING ACTION BUTTON (TTS)
      // ===============================================
      floatingActionButton: Obx(() {
        if (controller.currentIndex.value != 0) return const SizedBox.shrink();

        // Determine Color based on Role
        Color btnColor = controller.userRole.role == "farmer"
            ? const Color(0xFF2E7D32)
            : controller.userRole.role == "fisherfolk"
                ? const Color(0xFF1565C0)
                : const Color(0xFFE65100);

        return FloatingActionButton(
          onPressed: () => controller.speakDailySummary(),
          backgroundColor: btnColor,
          child: Icon(
            controller.isSpeaking.value ? Icons.stop_circle : Icons.mic, 
            color: Colors.white,
            size: 28,
          ),
        );
      }),
      
      // ===============================================
      // 2. BODY (SWITCHER)
      // ===============================================
      body: Obx(() {
        if (controller.currentIndex.value == 1) {
           return const CommunityView(); 
        } else if (controller.currentIndex.value == 2) {
          return const RoleBasedMapView();
        }else if (controller.currentIndex.value == 3) {
          return const ProfileView();
        }
        return _buildDashboardView(controller);
      }),
      
      // ===============================================
      // 3. BOTTOM NAVIGATION
      // ===============================================
      bottomNavigationBar: Obx(() => NavigationBar(
        elevation: 0,
        backgroundColor: Colors.white,
        indicatorColor: controller.userRole.role == "farmer"
            ? const Color(0xFF2E7D32).withOpacity(0.2)
            : controller.userRole.role == "fisherfolk"
                ? const Color(0xFF1565C0).withOpacity(0.2)
                : const Color(0xFFE65100).withOpacity(0.2),
        selectedIndex: controller.currentIndex.value,
        onDestinationSelected: (index) => controller.changePage(index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: "Home"),
           NavigationDestination(icon: Icon(Icons.groups), label: "Community"), 
          NavigationDestination(icon: Icon(Icons.map), label: "Map"),
          NavigationDestination(icon: Icon(Icons.person), label: "Profile"),
        ],
      )),
    );
  }

  // --- DASHBOARD LOGIC ---
  Widget _buildDashboardView(HomeController controller) {
    return Stack(
      children: [
        // Background Circle
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              color: controller.userRole.role == "farmer"
                  ? const Color(0xFF2E7D32).withOpacity(0.1)
                  : controller.userRole.role == "fisherfolk"
                      ? const Color(0xFF1565C0).withOpacity(0.1)
                      : const Color(0xFFE65100).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
          ),
        ),

        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // UPDATED HEADER
                _buildHeader(controller),
        
                const SizedBox(height: 24),
        
                // Dynamic Content
                _buildRoleSpecificContent(controller), 
                _buildAIAlert(controller),
        
                
                const SizedBox(height: 80), 
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSpecificContent(HomeController controller) {
    switch (controller.userRole.role) {
      case "farmer":
        return const FarmerDashboardWidget();
      case "fisherfolk":
        return const FisherDashboardWidget();
      case "public":
      default:
        return const PublicDashboardWidget();
    }
  }

  // --- UPDATED HEADER WITH REFRESH & DYNAMIC GREETING ---
   // REPLACE THE OLD _buildHeader WITH THIS:
 Widget _buildHeader(HomeController controller) {
    return Column(
      children: [
        // 1. The Dynamic Header Bar
        Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          // CHANGE: Increased collapsed height from 50 to 60
          height: controller.isSearchActive.value ? 60 : 60, 
          child: controller.isSearchActive.value 
            ? _buildExpandedSearchBar(controller) 
            : _buildCollapsedHeader(controller),
        )),
        // 2. The Search Results Dropdown (Overlay)
        Obx(() {
          if (!controller.isSearchActive.value || controller.searchResults.isEmpty && controller.searchInputController.text.isEmpty) {
            return const SizedBox.shrink();
          }
          
          return Container(
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // A. "Use Current Location" Option (Always Top)
                ListTile(
                  leading: const Icon(Icons.my_location, color: Colors.red),
                  title: const Text("Use Current Location", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  onTap: () => controller.useCurrentLocation(),
                ),
                const Divider(height: 1),
                
                // B. API Results List
                ...controller.searchResults.map((city) {
                  return ListTile(
                    leading: const Icon(Icons.location_city, color: Colors.grey),
                    title: Text("${city['name']}, ${city['country'] ?? ''}"),
                    subtitle: Text("Lat: ${city['latitude']}  Lng: ${city['longitude']}", style: const TextStyle(fontSize: 12)),
                    onTap: () {
                      controller.selectCityLocation(
                        (city['latitude'] as num).toDouble(),
                        (city['longitude'] as num).toDouble(),
                        city['name']
                      );
                    },
                  );
                }).toList(),
              ],
            ),
          );
        }),
      ],
    );
  }

  // --- SUB-WIDGET: Collapsed State (Default) ---
  Widget _buildCollapsedHeader(HomeController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() => Text(
                controller.greeting.value,
                style: GoogleFonts.dmSans(fontSize: 16, color: Colors.grey[600]),
              )),
              
              // Clickable Location Row
              GestureDetector(
                onTap: controller.toggleSearch, // <--- Triggers Expansion
                child: Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.black54),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Obx(() => Text(
                        controller.location.value,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1B4332)),
                      )),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.keyboard_arrow_down, size: 20, color: Colors.grey), // Hint to user
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Search Icon Button (Alternative Trigger)
        IconButton(
          onPressed: controller.toggleSearch,
          icon: const Icon(Icons.search, size: 28, color: Colors.black87),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.all(8),
          ),
        ),
      ],
    );
  }

  // --- SUB-WIDGET: Expanded State (Typing) ---
  Widget _buildExpandedSearchBar(HomeController controller) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.searchInputController,
            autofocus: true,
            onChanged: controller.onSearchChanged,
            decoration: InputDecoration(
              hintText: "Search city (e.g. Kumasi)...",
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: IconButton(
                icon: const Icon(Icons.my_location, color: Colors.blue), // Quick GPS trigger inside bar
                onPressed: controller.useCurrentLocation,
                tooltip: "Use Current Location",
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: controller.toggleSearch,
          child: const Text("Cancel", style: TextStyle(color: Colors.black)),
        ),
      ],
    );
  }
  
  Widget _buildAIAlert(HomeController controller) {
    // We wrap in Obx to listen to the list changes
    return Obx(() {
      if (controller.isLoading.value) {
        return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
      }
      
      // Pass the list to our new auto-scrolling widget
      return AutoScrollingAiCard(advisories: controller.aiAdvisoryList);
    });
  }
}