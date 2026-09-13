// TODO: Update ApiConfig.baseUrl once Jeffrin deploys the Kotlin backend

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'mock_data_service.dart';

/// Configuration for the API connection
class ApiConfig {
  /// Base URL of the backend server.
  /// Currently set to Android emulator localhost placeholder.
  static String baseUrl = "http://10.0.2.2:8080";

  /// Timeout duration for API requests in seconds.
  static int timeoutSeconds = 8;
}

/// Service layer for communicating with the backend REST API with fallback to MockDataService.
class ApiService {
  /// Sends a chat query to the backend `/chat` endpoint.
  /// Falls back to [MockDataService.getMockAIResponse] if unreachable or on error.
  Future<String> getChatResponse(String query, {String language = "en"}) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'query': query, 'language': language}),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data.containsKey('response')) {
          return data['response'].toString();
        }
      }
      debugPrint("API response status ${response.statusCode}, falling back to mock data for getChatResponse");
      return MockDataService.getMockAIResponse(query);
    } catch (e) {
      debugPrint("API unreachable, falling back to mock data for getChatResponse");
      return MockDataService.getMockAIResponse(query);
    }
  }

  /// Fetches attendance data for a student from `/attendance?studentId=$studentId`.
  /// Falls back to mock attendance data if unreachable or on error.
  Future<Map<String, dynamic>> getAttendanceData(String studentId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/attendance?studentId=$studentId'),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      debugPrint("API response status ${response.statusCode}, falling back to mock data for getAttendanceData");
      return _getMockAttendanceFallback(studentId);
    } catch (e) {
      debugPrint("API unreachable, falling back to mock data for getAttendanceData");
      return _getMockAttendanceFallback(studentId);
    }
  }

  /// Fetches department info from `/departments?code=$departmentCode`.
  /// Falls back to mock department info if unreachable or on error.
  Future<Map<String, dynamic>> getDepartmentInfo(String departmentCode) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/departments?code=$departmentCode'),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      debugPrint("API response status ${response.statusCode}, falling back to mock data for getDepartmentInfo");
      return _getMockDepartmentFallback(departmentCode);
    } catch (e) {
      debugPrint("API unreachable, falling back to mock data for getDepartmentInfo");
      return _getMockDepartmentFallback(departmentCode);
    }
  }

  /// Fetches navigation data for a destination from `/navigation?destination=$destination`.
  /// Falls back to mock navigation data if unreachable or on error.
  Future<Map<String, dynamic>> getNavigationData(String destination) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/navigation?destination=$destination'),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      debugPrint("API response status ${response.statusCode}, falling back to mock data for getNavigationData");
      return _getMockNavigationFallback(destination);
    } catch (e) {
      debugPrint("API unreachable, falling back to mock data for getNavigationData");
      return _getMockNavigationFallback(destination);
    }
  }

  /// Performs a health check against `/health`.
  /// Returns true if status is 200, false on failure/timeout without throwing.
  Future<bool> checkHealth() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/health'),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("API unreachable, health check failed");
      return false;
    }
  }

  /// Helper method to check if the Kotlin backend is reachable.
  Future<bool> isBackendAvailable() async {
    return await checkHealth();
  }

  // Private fallback helpers utilizing MockDataService
  Map<String, dynamic> _getMockAttendanceFallback(String studentId) {
    final mockResponse = MockDataService.getMockAIResponse("attendance $studentId");
    return {
      "studentId": studentId,
      "details": mockResponse,
      "isMock": true,
    };
  }

  Map<String, dynamic> _getMockDepartmentFallback(String code) {
    final mockResponse = MockDataService.getMockAIResponse("department $code");
    return {
      "code": code,
      "details": mockResponse,
      "isMock": true,
    };
  }

  Map<String, dynamic> _getMockNavigationFallback(String destination) {
    final mockResponse = MockDataService.getMockAIResponse("where is $destination");
    return {
      "destination": destination,
      "details": mockResponse,
      "isMock": true,
    };
  }
}
