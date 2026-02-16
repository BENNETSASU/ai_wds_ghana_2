import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // 🔑 YOUR GEMINI API KEY - REPLACE WITH YOUR OWN KEY
  static const String apiKey = 'AIzaSyDqIzEbAuGEa94SVVyresyi11Iz2_fVllM';

  // General Chat Function
  Future<String> getChatResponse(String userMessage) async {
    try {
      // Create model instance with safety settings
      final model = GenerativeModel(
        model: 'gemini-2.5-flash', // Using stable model version
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 1024,
        ),
      );
      
      final content = [
        Content.text("""
You are a helpful Weather & Safety Assistant for Ghana. 
Keep your answers short (2-3 sentences), practical, and friendly.
Topics you help with: weather, farming advice, road safety, and general questions about Ghana.

User Question: $userMessage
""")
      ];

      final response = await model.generateContent(content);
      
      // Check if we got a valid response
      if (response.text != null && response.text!.isNotEmpty) {
        return response.text!;
      } else {
        return "I'm having trouble processing that. Could you rephrase your question?";
      }
      
    } catch (e) {
      print("AI Service Error: $e");
      
      // More specific error messages
      if (e.toString().contains('API key')) {
        return "API key error. Please check your Gemini API configuration.";
      } else if (e.toString().contains('quota')) {
        return "API quota exceeded. Please try again later.";
      } else if (e.toString().contains('network') || e.toString().contains('connection')) {
        return "Network error. Please check your internet connection.";
      } else {
        return "Sorry, I encountered an error. Please try again.";
      }
    }
  }

  // Weather Advisory Function (for other parts of your app)
  Future<String> getAdvisory({
    required String role,
    required List<String> details,
    required String language,
    required String weatherCondition,
    required double temp,
    required String location,
  }) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );

      // Construct a readable string of details
      String contextString = details.isEmpty ? "General" : details.join(", ");

      final prompt = '''
        You are an expert weather advisor in Ghana.
        Current weather in $location: $weatherCondition, Temp: $temp°C.
        
        User Profile: $role.
        Specific Focus: $contextString.
        Target Language: $language.
        
        Task: Give highly specific, actionable advice in $language.
        Rules:
        - If Farmer: Mention crops ($contextString).
        - Keep it under 30 words.
        - Tone: Local, helpful, authoritative.
        - IMPORTANT: Output ONLY the advice in $language. No English translation.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      return response.text ?? "Stay safe and watch the weather.";
    } catch (e) {
      print("AI Advisory Error: $e");
      return "Unable to generate advice right now. Stay alert.";
    }
  }
}