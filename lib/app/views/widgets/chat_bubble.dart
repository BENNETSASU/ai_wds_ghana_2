import 'package:ai_wds_ghana/app/views/widgets/audio_message_player.dart';
import 'package:ai_wds_ghana/app/views/widgets/file_message_bubble.dart';
import 'package:ai_wds_ghana/app/views/widgets/full_screen_Image_View.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart'; 

class ChatBubble extends StatelessWidget {
   final Map<String, dynamic> message;
   final VoidCallback? onLongPress; // <--- NEW

  const ChatBubble({super.key, required this.message, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final bool isMe = message['is_me'] ?? false;
    final String time = message['timestamp_str'] ?? "";
    final String content = message['content'] ?? "";
    final String type = message['type'] ?? 'text'; // 'text', 'image', 'audio', 'file'
    final String? mediaUrl = message['media_url'];

    return GestureDetector(
      onLongPress: onLongPress,
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: isMe ? const Color(0xFFE7FFDB) : Colors.white, // WhatsApp Green for Me
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: isMe ? const Radius.circular(12) : Radius.zero,
              bottomRight: isMe ? Radius.zero : const Radius.circular(12),
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 2, offset: const Offset(0, 1))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0), // Tight padding for media
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                
                // 1. MEDIA CONTENT
                if (type == 'image' && mediaUrl != null)
                  _buildImage(context, mediaUrl),
                
                if (type == 'audio' && mediaUrl != null)
                  _buildAudio(mediaUrl),
                  
                if (type == 'file' && mediaUrl != null)
                  _buildFile(mediaUrl),
      
                // 2. TEXT CONTENT (Caption or Message)
                if (content.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                    child: Text(
                      content,
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ),
      
                // 3. TIMESTAMP & TICKS
                Padding(
                  padding: const EdgeInsets.only(right: 6, bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const SizedBox(width: 4), // Spacer
                      Text(
                        time,
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.done_all, size: 16, color: Colors.blue), // Blue ticks
                      ]
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

Widget _buildImage(BuildContext context, String url) {
    return GestureDetector(
      onTap: () => Get.to(() => FullScreenImageView(imageUrl: url)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        constraints: const BoxConstraints(maxHeight: 250),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: DecorationImage(
            image: NetworkImage(url),
            fit: BoxFit.cover,
          ),
        ),
        child: ClipRRect(
           borderRadius: BorderRadius.circular(8),
           child: Image.network(
             url, 
             fit: BoxFit.cover,
             loadingBuilder: (context, child, loadingProgress) {
               if (loadingProgress == null) return child;
               return Container(
                 height: 150,
                 color: Colors.grey[200],
                 child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
               );
             },
             errorBuilder: (c, e, s) => const SizedBox(height: 100, child: Center(child: Icon(Icons.broken_image))),
           ),
        ),
      ),
    );
  }

  Widget _buildAudio(String url) {
    // AudioPlayer widget usually has its own padding/decoration, 
    // so we wrap it to fit nicely inside the bubble.
    return SizedBox(
      width: 250, // Fixed width for audio player
      child: AudioMessagePlayer(url: url),
    );
  }

  Widget _buildFile(String url) {
    String fileName = "Document";
    try {
      fileName = Uri.decodeFull(Uri.parse(url).path.split('/').last).split('/').last;
    } catch (_) {}

    return SizedBox(
      width: 240,
      child: FileMessageBubble(fileUrl: url, fileName: fileName),
    );
  }



}

// --- AUDIO PLAYER WIDGET ---
class _AudioPlayerWidget extends StatefulWidget {
  final String url;
  final bool isMe;

  const _AudioPlayerWidget({required this.url, required this.isMe});

  @override
  State<_AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<_AudioPlayerWidget> {
  final AudioPlayer _player = AudioPlayer();
  bool isPlaying = false;
  Duration duration = Duration.zero;
  Duration position = Duration.zero;

  @override
  void initState() {
    super.initState();
    
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => isPlaying = state == PlayerState.playing);
    });

    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => position = p);
    });

    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => duration = d);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _togglePlay() async {
    if (isPlaying) {
      await _player.pause();
    } else {
      await _player.play(UrlSource(widget.url));
    }
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240, 
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: widget.isMe ? Colors.green[100] : Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _togglePlay,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: widget.isMe ? const  Color.fromARGB(255, 1, 20, 18) : Colors.grey[400],
              child: Icon(
                isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: SliderComponentShape.noOverlay,
                    trackHeight: 3,
                    activeTrackColor: widget.isMe ? const  Color.fromARGB(255, 1, 20, 18) : Colors.grey[600],
                    inactiveTrackColor: Colors.grey[300],
                    thumbColor: widget.isMe ? const  Color.fromARGB(255, 1, 20, 18) : Colors.grey[600],
                  ),
                  child: Slider(
                    min: 0,
                    max: duration.inSeconds.toDouble() > 0 ? duration.inSeconds.toDouble() : 1,
                    value: position.inSeconds.toDouble().clamp(0, duration.inSeconds.toDouble()),
                    onChanged: (value) async {
                      final position = Duration(seconds: value.toInt());
                      await _player.seek(position);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(position), style: TextStyle(fontSize: 10, color: Colors.grey[700])),
                      Text(_formatDuration(duration), style: TextStyle(fontSize: 10, color: Colors.grey[700])),
                    ],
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