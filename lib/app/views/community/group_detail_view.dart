import 'dart:io';
import 'package:ai_wds_ghana/app/controllers/chat_detail_controller.dart';
import 'package:ai_wds_ghana/app/views/widgets/broadcast_card.dart';
import 'package:ai_wds_ghana/app/views/widgets/chat_bubble.dart'; 
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart' as foundation;

class GroupDetailView extends StatelessWidget {
  final String groupId;
  final String groupName;
  final String groupType; 

  const GroupDetailView({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.groupType,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ChatDetailController(groupId: groupId, groupType: groupType),
      tag: groupId,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFEFE7DE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        // --- NEW: UNJOIN BUTTON (ACTIONS) ---
        actions: [
          Obx(() {
            // Only show if the user is currently a member
            if (controller.isMember.value) {
              return IconButton(
                icon: const Icon(Icons.group_remove, color: Colors.white), // "Unjoin" Icon
                tooltip: "Leave Group",
                onPressed: () {
                  // Show confirmation dialog before leaving
                  Get.defaultDialog(
                    title: "Leave Group?",
                    titleStyle: const TextStyle(color: Color(0xFF075E54), fontWeight: FontWeight.bold),
                    middleText: "You will no longer receive notifications or be able to post in this group.",
                    textCancel: "Cancel",
                    textConfirm: "Leave",
                    confirmTextColor: Colors.white,
                    buttonColor: Colors.red,
                    onConfirm: () {
                      controller.joinGroup(); // This toggles membership OFF
                      Get.back(); // Close the dialog
                      Get.snackbar("Left Group", "You have successfully left the group.");
                    },
                  );
                },
              );
            }
            return const SizedBox.shrink(); // Hide if not a member
          })
        ],
        // ------------------------------------
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              child: Icon(
                groupType == 'official' ? Icons.verified : Icons.groups,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(groupName, style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis),
                  Obx(() => Text(
                    "${controller.subscriberCount.value} subscribers",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
      
      body: Column(
        children: [
          // --- MESSAGES LIST ---
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
            if (groupType == 'official') {
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.messages.length,
                  separatorBuilder: (c, i) => const SizedBox(height: 16),
                  itemBuilder: (ctx, index) => BroadcastCard(
                      post: controller.messages[index],
                      // NEW CALLBACKS
                      onVote: (type) => controller.votePost(controller.messages[index]['id'], type),
                      onComment: () => controller.openComments(controller.messages[index]['id']),
                      // NEW:
                      onLongPress: () => controller.showAdminOptions(controller.messages[index]),
                  ),
                );
              }
              // SOCIAL: REVERSED LIST FOR CHAT
              return ListView.builder(
                controller: controller.scrollController,
                padding: const EdgeInsets.all(16),
                reverse: true, // <--- REVERSED (Bottom is index 0)
                // Add 1 for the loading spinner at the end
                itemCount: controller.messages.length + 1, 
                itemBuilder: (ctx, index) {
                  // A. LOADING SPINNER (At the top/end of list)
                  if (index == controller.messages.length) {
                    return Obx(() => controller.isLoadingMore.value 
                        ? const Center(child: Padding(
                            padding: EdgeInsets.all(8.0), 
                            child: CircularProgressIndicator.adaptive()
                          )) 
                        : const SizedBox.shrink());
                  }

                  // B. CHAT BUBBLE
                  return ChatBubble(message: controller.messages[index], onLongPress: () => controller.showAdminOptions(controller.messages[index]),);
                },
              );
            }),
          ),

          // --- FOOTER ---
          if (groupType == 'social')
            Obx(() {
              if (!controller.isMember.value) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: ElevatedButton(
                    onPressed: controller.joinGroup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF075E54),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("JOIN GROUP TO PARTICIPATE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                );
              }
              return _buildWhatsAppInput(controller);
            }),
        ],
      ),
    );
  }

  // Same input method as before (Condensed for brevity, ensure you copy the full logic provided previously)
  Widget _buildWhatsAppInput(ChatDetailController controller) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(() {
          if (controller.selectedImage.value != null) {
             return Container(
               padding: const EdgeInsets.all(10), color: Colors.grey[200],
               child: Row(children: [
                 Image.file(controller.selectedImage.value!, height: 80, width: 80, fit: BoxFit.cover),
                 const Spacer(), IconButton(icon: const Icon(Icons.close), onPressed: controller.clearSelectedImage)
               ])
             );
          }
          if (controller.selectedFile.value != null) {
             return Container(
               padding: const EdgeInsets.all(10), color: Colors.grey[200],
               child: Row(children: [
                 const Icon(Icons.description, color: Colors.red), const SizedBox(width: 8),
                 Expanded(child: Text(controller.selectedFileName.value)),
                 IconButton(icon: const Icon(Icons.close), onPressed: controller.clearSelectedFile)
               ])
             );
          }
          return const SizedBox.shrink();
        }),
        Obx(() {
          if (controller.isRecording.value) {
            return Container(
              padding: const EdgeInsets.all(12), color: Colors.white,
              child: Row(children: [
                IconButton(icon: const Icon(Icons.delete, color: Colors.grey), onPressed: controller.cancelRecording),
                Expanded(child: Text("Recording... ${controller.recordDuration.value}s", textAlign: TextAlign.center)),
                IconButton(icon: Icon(controller.isPaused.value ? Icons.mic : Icons.pause), onPressed: () => controller.isPaused.value ? controller.resumeRecording() : controller.pauseRecording()),
                IconButton(icon: const Icon(Icons.send, color: Color(0xFF075E54)), onPressed: controller.stopRecordingAndSend),
              ]),
            );
          }
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  child: Row(children: [
                    IconButton(icon: Icon(controller.isEmojiVisible.value ? Icons.keyboard : Icons.emoji_emotions_outlined, color: Colors.grey), onPressed: controller.toggleEmojiPicker),
                    Expanded(child: TextField(controller: controller.textController, focusNode: controller.focusNode, decoration: const InputDecoration(hintText: "Message", border: InputBorder.none))),
                    IconButton(icon: const Icon(Icons.attach_file, color: Colors.grey), onPressed: controller.pickFile),
                    if (!controller.isTyping.value) IconButton(icon: const Icon(Icons.camera_alt, color: Colors.grey), onPressed: controller.pickImage),
                  ]),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () { if(controller.isTyping.value || controller.selectedImage.value != null || controller.selectedFile.value != null) {
                  controller.sendData();
                } else {
                  controller.startRecording();
                } },
                child:
                
                 CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFF075E54),
                      child: controller.isSending.value
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                color: Colors.white, 
                                strokeWidth: 2.5
                              ),
                            )
                          : Icon(
                              (controller.isTyping.value || controller.selectedImage.value != null || controller.selectedFile.value != null)
                                  ? Icons.send
                                  : Icons.mic,
                              color: Colors.white,
                            ),
                    ),
              )
            ]),
          );
        }),
        Obx(() {
          if (!controller.isEmojiVisible.value) return const SizedBox.shrink();
          return SizedBox(
            height: 256,
            child: emoji.EmojiPicker(
              onEmojiSelected: (category, emoji) => controller.onEmojiSelected(category, emoji),
              onBackspacePressed: controller.onBackspacePressed,
              config: emoji.Config(
                height: 256, checkPlatformCompatibility: true,
                emojiViewConfig: const emoji.EmojiViewConfig(columns: 7, backgroundColor: Color(0xFFF2F2F2)),
                categoryViewConfig: const emoji.CategoryViewConfig(
                  initCategory: emoji.Category.RECENT, indicatorColor: Color(0xFF075E54), iconColorSelected: Color(0xFF075E54), backspaceColor: Color(0xFF075E54), backgroundColor: Color(0xFFF2F2F2)
                ),
                bottomActionBarConfig: const emoji.BottomActionBarConfig(backgroundColor: Color(0xFFF2F2F2), buttonColor: Color(0xFFF2F2F2)),
                searchViewConfig: const emoji.SearchViewConfig(backgroundColor: Color(0xFFF2F2F2)),
              ),
            ),
          );
        })
      ],
    );
  }
}
 