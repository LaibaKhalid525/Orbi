import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class DashboardAIService {
  static const String _baseUrl = 'http://localhost:8001';

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAccessToken) ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Ask Orbi anything
  static Future<String> askOrbi(String question, {String? context}) async {
    try {
      final headers = await _headers();
      final body = {
        'question': question,
        if (context != null) 'context': context,
      };

      final response = await http
          .post(
            Uri.parse('$_baseUrl/ai/ask'), // ✅ FIXED ENDPOINT
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['answer'] as String;
      }
      return 'Sorry, I could not process that right now.';
    } catch (e) {
      debugPrint('AI ask error: $e');
      return 'Could not connect to AI service. Is the backend running?';
    }
  }

  /// Daily briefing
  static Future<String> getDailyBriefing() async {
    try {
      final headers = await _headers();

      final response = await http
          .get(
            Uri.parse('$_baseUrl/ai/daily-briefing'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['briefing'] as String;
      }
      return 'Could not generate briefing right now.';
    } catch (e) {
      debugPrint('AI briefing error: $e');
      return 'Could not connect to AI service.';
    }
  }

  /// Task summary
  static Future<String> getTaskSummary() async {
    try {
      final headers = await _headers();

      final response = await http
          .get(
            Uri.parse('$_baseUrl/ai/task-summary'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['summary'] as String;
      }
      return 'Could not generate summary right now.';
    } catch (e) {
      debugPrint('AI summary error: $e');
      return 'Could not connect to AI service.';
    }
  }

  /// Smart task creation
  static Future<Map<String, dynamic>> createSmartTask(String text) async {
    try {
      final headers = await _headers();
      final body = {'text': text};

      final response = await http
          .post(
            Uri.parse('$_baseUrl/ai/smart-task'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'error': 'Could not create task.'};
    } catch (e) {
      debugPrint('AI smart-task error: $e');
      return {'error': 'Could not connect to AI service.'};
    }
  }

  /// Draft email
  static Future<String> draftEmail({
    required String recipient,
    required String purpose,
    String tone = 'professional',
    String? extraDetails,
  }) async {
    try {
      final headers = await _headers();

      final body = {
        'recipient': recipient,
        'purpose': purpose,
        'tone': tone,
        if (extraDetails != null) 'extra_details': extraDetails,
      };

      final response = await http
          .post(
            Uri.parse('$_baseUrl/ai/draft-email'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['draft'] as String;
      }
      return 'Could not draft email right now.';
    } catch (e) {
      debugPrint('AI email error: $e');
      return 'Could not connect to AI service.';
    }
  }

  /// Rewrite text
  static Future<String> rewriteText(String text,
      {String style = 'professional'}) async {
    try {
      final headers = await _headers();
      final body = {'text': text, 'style': style};

      final response = await http
          .post(
            Uri.parse('$_baseUrl/ai/rewrite'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['rewritten'] as String;
      }
      return 'Could not rewrite text right now.';
    } catch (e) {
      debugPrint('AI rewrite error: $e');
      return 'Could not connect to AI service.';
    }
  }
}