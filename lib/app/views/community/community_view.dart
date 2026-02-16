import 'package:ai_wds_ghana/app/controllers/community_controller.dart';
import 'package:ai_wds_ghana/app/views/community/group_detail_view.dart';
import 'package:ai_wds_ghana/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CommunityView extends StatelessWidget {
  const CommunityView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CommunityController());

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
       title: Obx(() {
          if (controller.isSearchActive.value) {
            return TextField(
              autofocus: true,
              style: GoogleFonts.dmSans(color: Colors.black),
              decoration: const InputDecoration(
                hintText: "Search groups...",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey),
              ),
              onChanged: (val) => controller.searchQuery.value = val,
            );
          }
          return Text("Community Hub", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, color: Colors.black));
        }),
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              controller.isSearchActive.value ? Icons.close : Icons.search, 
              color: Colors.black
            ),
            onPressed: controller.toggleSearch,
          )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
// If search is empty and no groups found
        if (controller.myGroups.isEmpty && controller.recommendedGroups.isEmpty) {
           return Center(
             child: Text(
               controller.searchQuery.value.isEmpty ? "No groups found." : "No matches for '${controller.searchQuery.value}'",
               style: GoogleFonts.dmSans(color: Colors.grey),
             )
           );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SECTION 1: MY GROUPS (Horizontal Scroll)
              if (controller.myGroups.isNotEmpty) ...[
                Text("My Groups", style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140, 
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.myGroups.length,
                    itemBuilder: (context, index) {
                      return _buildMyGroupCard(controller.myGroups[index]);
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // SECTION 2: RECOMMENDED (Vertical List)
              Text("Explore Channels", style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.recommendedGroups.length,
                itemBuilder: (context, index) {
                  return _buildExploreCard(controller, controller.recommendedGroups[index]);
                },
              ),
            ],
          ),
        );
      }),
      // ✅ NEW: Cute Black Circular AI Button (Bottom Right)
      floatingActionButton: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              Get.toNamed(Routes.AI_CHAT);
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Weather + Bot combined icon
                Icon(
                  PhosphorIcons.cloudSun(PhosphorIconsStyle.fill),
                  color: Colors.white,
                  size: 28,
                ),
                // Small robot badge overlay
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32), // Green accent
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    child: Icon(
                      PhosphorIcons.robot(PhosphorIconsStyle.fill),
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat, // Bottom-right position
    );
  }

  // --- CARD 1: Horizontal "My Group" Card ---
  Widget _buildMyGroupCard(Map<String, dynamic> group) {
    // FALLBACKS ADDED HERE
    String name = group['name'] ?? "Unknown Group";
    String type = group['type'] ?? "social";
    
    return GestureDetector( 
      onTap: () {
        Get.to(() => GroupDetailView(
          groupId: group['id'], 
          groupName: name, 
          groupType: type
        ));
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(group['icon'] ?? Icons.group, color: group['color'] ?? Colors.grey, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name, 
                  maxLines: 2, 
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14)
                ),
                const SizedBox(height: 4),
                Text(
                  type == 'official' ? "Official Broadcast" : "Social Group",
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // --- CARD 2: Vertical "Explore" Card ---
  Widget _buildExploreCard(CommunityController controller, Map<String, dynamic> group) {
    bool isFollowed = group['is_followed'] ?? false;
    
    // SAFETY FALLBACKS TO PREVENT CRASHES
    String name = group['name'] ?? "Unknown Channel";
    String desc = group['description'] ?? "No description available";
    String subs = "${group['subscribers'] ?? 0}";
    String type = group['type'] ?? "social";

    return GestureDetector(
      onTap: () {
        Get.to(() => GroupDetailView(
          groupId: group['id'], 
          groupName: name, 
          groupType: type
        ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Icon Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (group['color'] as Color? ?? Colors.grey).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(group['icon'] ?? Icons.group, color: group['color'] ?? Colors.grey, size: 28),
            ),
            const SizedBox(width: 16),
            
            // Text Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // FLEXIBLE FIX + NULL SAFETY
                      Flexible( 
                        child: Text(
                          name, 
                          style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      if (type == 'official') ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, size: 14, color: Colors.blue),
                      ]
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(desc, style: TextStyle(color: Colors.grey[600], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text("👥 $subs subscribers", style: TextStyle(color: Colors.grey[400], fontSize: 11)),
                ],
              ),
            ),

            // Follow Button
            ElevatedButton(
              onPressed: () => controller.toggleFollow(group['id']),
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowed ? Colors.grey[200] : Colors.black,
                foregroundColor: isFollowed ? Colors.black : Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(isFollowed ? "Joined" : "Join"),
            ),
          ],
        ),
      ),
    );
  }
}