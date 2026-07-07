import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiClient {
  final String baseUrl;

  ApiClient({String? baseUrl})
      : baseUrl = baseUrl ?? _getDefaultBaseUrl();

  static String _getDefaultBaseUrl() {
    // Use your actual computer IP
    return 'http://192.168.31.164:3000';
  }

  Future<String?> chat(String query, String languageCode) async {
    try {
      final url = Uri.parse('$baseUrl/api/chat');
      if (kDebugMode) {
        print('🌐 Calling backend: $url');
        print('📤 Query: "$query", Language: $languageCode');
      }

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'query': query, 'language': languageCode}),
      ).timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        print('📥 Response status: ${response.statusCode}');
        print('📥 Response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['answer'] as String?;
      } else {
        return null;
      }
    } catch (e) {
      print('❌ Backend call failed: $e');
      return null;
    }
  }
}