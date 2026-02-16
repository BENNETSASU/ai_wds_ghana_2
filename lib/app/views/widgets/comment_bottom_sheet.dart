import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CommentBottomSheet extends StatelessWidget {
  final String postId;
  // In a real app, you'd fetch comments based on postId
  final comments = [
    {"author": "Kojo", "text": "I can confirm this. Heavy clouds in Adenta.", "time": "2m ago"},
    {"author": "Ama", "text": "Is it safe to travel to Kasoa?", "time": "5m ago"},
  ].obs;

  final TextEditingController _commentController = TextEditingController();

  CommentBottomSheet({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom, // Handle keyboard
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      height: MediaQuery.of(context).size.height * 0.6, // Half screen
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
          ),
          Text("Comments", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 16)),
          const Divider(),

          // Comment List
          Expanded(
            child: Obx(() => ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: comments.length,
              itemBuilder: (context, index) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: Text(comments[index]['author']![0], style: const TextStyle(color: Colors.blue)),
                  ),
                  title: Text(comments[index]['author']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(comments[index]['text']!, style: const TextStyle(color: Colors.black87)),
                  trailing: Text(comments[index]['time']!, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                );
              },
            )),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: "Add a comment...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: () {
                    if (_commentController.text.isNotEmpty) {
                      comments.add({
                        "author": "You",
                        "text": _commentController.text,
                        "time": "Just now"
                      });
                      _commentController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}