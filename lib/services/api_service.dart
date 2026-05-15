import 'dart:convert';

import 'package:flutter_application_1/models/bet_model.dart';
import 'package:flutter_application_1/services/auth_session.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://parthdemorabitmq.onrender.com/api";
  // static const String baseUrl = "https://10.231.17.226:5000/api";

  /// POST `/auth/user/login` — body `{ userId, password }`.
  /// Server should verify `password` with bcrypt against the stored hash (HTTPS in transit).
  /// Returns raw JWT string, or throws [ApiException] on failure.
  static Future<String> login({
    required String userId,
    required String password,
  }) async {
    final uri = Uri.parse("$baseUrl/auth/user/login");
    final response = await http.post(
      uri,
      headers: const {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId, "password": password}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        response.statusCode,
        _parseErrorMessage(response.body) ?? "Login failed",
      );
    }

    final token = _extractToken(response.body);
    if (token == null || token.isEmpty) {
      throw ApiException(response.statusCode, "No token in response");
    }
    return token;
  }

  static String? _extractToken(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('"') && trimmed.endsWith('"')) {
      try {
        return jsonDecode(trimmed) as String?;
      } catch (_) {}
    }
    try {
      final data = jsonDecode(body);
      if (data is String) return data;
      if (data is Map<String, dynamic>) {
        return data['token']?.toString() ??
            data['jwt']?.toString() ??
            data['accessToken']?.toString() ??
            data['access_token']?.toString();
      }
    } catch (_) {}
    return null;
  }

  static String? _parseErrorMessage(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map) {
        return data['message']?.toString() ??
            data['error']?.toString() ??
            data['detail']?.toString();
      }
    } catch (_) {}
    return body.isEmpty ? null : body;
  }

  static Future<void> sendBetList({
    required String userId,
    required List<BetModel> bets,
  }) async {
    final headers = <String, String>{
      "Content-Type": "application/json",
    };
    final token = AuthSession.jwt;
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }

    await http.post(
      Uri.parse("$baseUrl/select-number"),
      headers: headers,
      body: jsonEncode({
        "userId": userId,
        "bets": bets.map((bet) => bet.toJson()).toList(),
      }),
    );
  }

  static Future<int> getMyWalletBalance() async {
  final headers = <String, String>{
    "Content-Type": "application/json",
  };

  final token = AuthSession.jwt;
  if (token != null && token.isNotEmpty) {
    headers["Authorization"] = "Bearer $token";
  }

  final response = await http.get(
    Uri.parse("$baseUrl/wallet/my-wallet"),
    headers: headers,
  );

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw ApiException(
      response.statusCode,
      _parseErrorMessage(response.body) ?? "Failed to fetch wallet",
    );
  }

  final data = jsonDecode(response.body);

  return data["wallet"]["balance"] ?? 0;
}
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => message;
}