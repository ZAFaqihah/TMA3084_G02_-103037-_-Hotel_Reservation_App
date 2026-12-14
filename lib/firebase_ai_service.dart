// coverage:ignore-file
// Thin wrapper around Firebase AI Logic (Gemini Developer API).
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import 'ai_service.dart';

/// Active models supported by Firebase AI Logic.
const geminiModels = ['gemini-3.5-flash-lite', 'gemini-3.8-flash'];

class FirebaseAiService implements AiService {
  @override
  Future<String> ask(String prompt) async {
    Object? lastError;
    for (final name in geminiModels) {
      try {
        final model = FirebaseAI.googleAI().generativeModel(
          model: name,
          systemInstruction: Content.system(
            'You are a helpful assistant inside a hotel reservation app. '
            'Answer in 3 short sentences or fewer.',
          ),
        );
        final response = await model
            .generateContent([Content.text(prompt)])
            .timeout(const Duration(seconds: 45));
        final text = response.text?.trim();
        if (text == null || text.isEmpty) {
          throw const AiException('The AI gave an empty answer. Try again.');
        }
        debugPrint('Gemini answered with model $name');
        return text;
      } on AiException {
        rethrow;
      } catch (e) {
        debugPrint('Gemini model $name failed: $e');
        lastError = e;
      }
    }
    if (lastError is QuotaExceeded) throw const RateLimitException();
    if (lastError is FirebaseAIException) {
      throw AiException('The AI could not answer: ${lastError.message}');
    }
    throw AiException('The AI could not answer: $lastError');
  }
}
