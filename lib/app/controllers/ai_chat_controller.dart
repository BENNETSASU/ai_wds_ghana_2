import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/ai_service.dart';

/// Simple model for a chat message
class ChatMessage {
  final String text;
  final bool isUser; // true = User (Right side), false = AI (Left side)
  
  ChatMessage({required this.text, required this.isUser});
}

class AIChatController extends GetxController {
  // Initialize our AI Service
  final AIService _aiService = AIService();
  
  // UI Controllers
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // Observables for the UI
  var messages = <ChatMessage>[].obs;
  var isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Add a welcoming start message
    messages.add(ChatMessage(
      text: "Hello! 👋 I'm your Weather & Safety Assistant. Ask me about farming advice, road conditions, or weather forecasts in Ghana.", 
      isUser: false
    ));
  }

  void sendMessage() async {
    // 1. Get and Validate Text
    final text = textController.text.trim();
    if (text.isEmpty) return;

    // 2. Add User Message to Chat immediately
    messages.add(ChatMessage(text: text, isUser: true));
    
    // 3. Clear Input & Set Loading State
    textController.clear();
    isTyping.value = true;
    _scrollToBottom();

    try {
      // 4. Call Gemini AI
      final response = await _aiService.getChatResponse(text);
      
      // 5. Add AI Response to Chat
      messages.add(ChatMessage(text: response, isUser: false));
      
    } catch (e) {
      // 6. Handle Errors
      print("AI Chat Error: $e");
      messages.add(ChatMessage(
        text: "Oops! Something went wrong. Please try again.", 
        isUser: false
      ));
    } finally {
      // 7. Cleanup (Stop typing animation & Scroll)
      isTyping.value = false;
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    // Small delay ensures the new message is rendered before we scroll
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  
  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}