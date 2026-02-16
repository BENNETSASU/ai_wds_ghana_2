import 'package:ai_wds_ghana/app/views/widgets/audio_message_player.dart';
import 'package:ai_wds_ghana/app/views/widgets/file_message_bubble.dart';
import 'package:ai_wds_ghana/app/views/widgets/full_screen_Image_View.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; 
import 'package:url_launcher/url_launcher.dart';

class BroadcastCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final Function(String) onVote;
  final VoidCallback onComment;
  final VoidCallback? onLongPress; // <--- NEW

  const BroadcastCard({
    super.key,
    required this.post,
    required this.onVote,
    required this.onComment, this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    int upvotes = post['upvotes'] ?? 0;
    int downvotes = post['downvotes'] ?? 0;
    int commentCount = post['comments_count'] ?? 0;
    
    // NEW: Check what the user voted (set by Controller)
    String? userVote = post['user_vote_type']; // 'up', 'down', or null
    
    String authorName = post['author_name'] ?? "Official Source";
    String timestamp = post['timestamp_str'] ?? "Just now";
    String content = post['content'] ?? "";

    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF075E54),
                    child: Icon(Icons.campaign, size: 20, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(timestamp, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            
            // 2. CONTENT
            if (content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(content, style: const TextStyle(fontSize: 16, height: 1.4)),
              ),
            
            // 3. MEDIA (Image/Audio)
            _buildMediaContent(context, post),
      
            const Divider(height: 24),
      
            // 4. ACTION BAR (With Colors)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  // UPVOTE BUTTON
                  _buildActionButton(
                    icon: userVote == 'up' ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
                    label: "$upvotes",
                    // Turn BLUE if upvoted
                    color: userVote == 'up' ? Colors.blue[700]! : Colors.grey[700]!,
                    onTap: () => onVote('up'),
                  ),
                  const SizedBox(width: 16),
                  
                  // DOWNVOTE BUTTON
                  _buildActionButton(
                    icon: userVote == 'down' ? Icons.thumb_down_alt : Icons.thumb_down_alt_outlined,
                    label: "$downvotes",
                    // Turn RED if downvoted
                    color: userVote == 'down' ? Colors.red[700]! : Colors.grey[700]!,
                    onTap: () => onVote('down'),
                  ),
                  
                  const Spacer(),
                  
                  // COMMENT
                  _buildActionButton(
                    icon: Icons.mode_comment_outlined,
                    label: "$commentCount Comments",
                    color: const Color(0xFF075E54),
                    onTap: onComment,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- MEDIA CONTENT BUILDER ---
  Widget _buildMediaContent(BuildContext context, Map<String, dynamic> post) {
    String? url = post['media_url'];
    String type = post['type'] ?? 'text';

    if (url == null || url.isEmpty) return const SizedBox.shrink();

    // A. IMAGE (Clickable)
    if (type == 'image') {
      return GestureDetector(
        onTap: () => Get.to(() => FullScreenImageView(imageUrl: url)), // <--- OPEN VIEWER
        child: Container(
          margin: const EdgeInsets.only(top: 8),
          height: 200,
          width: double.infinity,
          color: Colors.grey[200],
          child: Hero( // Hero animation for smooth transition
            tag: url,
            child: Image.network(
              url, 
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
            ),
          ),
        ),
      );
    } 
    // B. AUDIO
    else if (type == 'audio') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: AudioMessagePlayer(url: url),
      );
    }
    // C. FILE (PDF/DOC) - NEW  
    else if (type == 'file') {
      // Try to extract a clean filename from the URL if possible, or pass a default
      // Firebase URLs usually look like ".../o/folder%2Ffilename.pdf?alt..."
      String fileName = "Document";
      try {
        // Simple decode to get the name after the last slash but before query params
        Uri uri = Uri.parse(url);
        String path = uri.path; // "/v0/b/.../o/chat_documents%2Ffilename.pdf"
        String rawName = path.split('/').last; // "chat_documents%2Ffilename.pdf"
        fileName = Uri.decodeFull(rawName).split('/').last; // "filename.pdf"
      } catch (e) {
        // Fallback
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: FileMessageBubble(
          fileUrl: url, 
          fileName: fileName
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

