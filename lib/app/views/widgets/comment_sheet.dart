import 'package:ai_wds_ghana/app/controllers/chat_detail_controller.dart';
import 'package:ai_wds_ghana/app/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CommentSheet extends StatelessWidget {
  final String groupId;
  final String messageId;

  const CommentSheet({super.key, required this.groupId, required this.messageId});

  @override
  Widget build(BuildContext context) {
    // Find the existing controller
    final controller = Get.find<ChatDetailController>(tag: groupId);
    final dbService = DatabaseService();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75, // 75% Screen Height
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // 1. HANDLE BAR
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const Text("Comments", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Divider(),

          // 2. COMMENTS LIST (Stream)
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: dbService.getCommentsStream(groupId, messageId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No comments yet. Be the first!", style: TextStyle(color: Colors.grey)));
                }

                // --- THREADING LOGIC (In Memory) ---
                final allComments = snapshot.data!;
                // Filter only Top-Level comments (where parent_id is null)
                final rootComments = allComments.where((c) => c['parent_id'] == null).toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: rootComments.length,
                  itemBuilder: (ctx, index) {
                    final root = rootComments[index];
                    // Find children for this root
                    final replies = allComments.where((c) => c['parent_id'] == root['id']).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // RENDER PARENT
                        _CommentTile(
                          comment: root,
                          isReply: false,
                          onReply: () => controller.setReplyTo(root['id'], root['author_name']),
                        ),
                        
                        // RENDER CHILDREN (Indented)
                        if (replies.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 32, top: 4), // <--- INDENTATION
                            child: Column(
                              children: replies.map((reply) => _CommentTile(
                                comment: reply,
                                isReply: true,
                                onReply: () => controller.setReplyTo(root['id'], reply['author_name']), // Reply to parent thread
                              )).toList(),
                            ),
                          ),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          // 3. INPUT AREA
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), // Extra bottom padding for safety
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, -2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // "Replying to..." Indicator
                Obx(() {
                  if (controller.replyToCommentId.value == null) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("Replying to ${controller.replyToAuthorName.value}", style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: controller.cancelReply,
                          child: const Icon(Icons.close, size: 14, color: Colors.grey),
                        )
                      ],
                    ),
                  );
                }),

                // Input Field
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.commentController,
                        decoration: InputDecoration(
                          hintText: "Write a comment...",
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() => IconButton(
                      onPressed: controller.isPostingComment.value ? null : () => controller.sendComment(messageId),
                      icon: controller.isPostingComment.value 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send, color: Color(0xFF075E54)),
                    )),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// --- HELPER WIDGET FOR SINGLE COMMENT ---
class _CommentTile extends StatelessWidget {
  final Map<String, dynamic> comment;
  final bool isReply;
  final VoidCallback onReply;

  const _CommentTile({required this.comment, required this.isReply, required this.onReply});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: isReply ? 12 : 16, // Smaller avatar for replies
            backgroundColor: Colors.grey[300],
            child: Text(comment['author_name'][0], style: TextStyle(fontSize: isReply ? 10 : 12, color: Colors.black54)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Name + Time)
                Row(
                  children: [
                    Text(comment['author_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 8),
                    Text(comment['timestamp_str'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 2),
                
                // Content
                Text(comment['content'], style: const TextStyle(fontSize: 14)),
                
                // Reply Button
                GestureDetector(
                  onTap: onReply,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: const Text("Reply", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}