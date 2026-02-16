// ----------------------------------------------------------------
// 🎭 ANIMATION HELPER: BOUNCING EMOJI
// ----------------------------------------------------------------
import 'package:flutter/material.dart';

class BouncingEmoji extends StatefulWidget {
  final String emoji;
  final double size;
  const BouncingEmoji({super.key, required this.emoji, this.size = 28});

  @override
  State<BouncingEmoji> createState() => _BouncingEmojiState();
}

class _BouncingEmojiState extends State<BouncingEmoji> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Text(widget.emoji, style: TextStyle(fontSize: widget.size)),
    );
  }
}