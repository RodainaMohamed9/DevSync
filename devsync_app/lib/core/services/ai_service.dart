import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/recommendations/models/recommendation_model.dart';

class AIService {
  static const String baseUrl = 'http://localhost:3000'; 

  Future<List<Recommendation>> getRecommendations({
    required Map<String, dynamic> developerProfile,
    required List<Map<String, dynamic>> candidateProjects,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/recommend'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'developerProfile': developerProfile,
          'candidateProjects': candidateProjects,
        }),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String rawAiText = data['recommendations'];

        // Clean the response from markdown formatting
        String cleanedJson = rawAiText
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();

        List<dynamic> parsedList = jsonDecode(cleanedJson);
        
        return parsedList
            .map((item) => Recommendation.fromJson(item))
            .toList();
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      print('AI Service Error: $e');
      throw Exception('Failed to get recommendations');
    }
  }
}