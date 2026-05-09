import 'dart:convert';
import 'package:flutter_application_1/models/bet_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://parthdemorabitmq.onrender.com/api";

  // static Future<void> selectNumber(int number) async {
  //   await http.post(
  //     Uri.parse("$baseUrl/select-number"),
  //     headers: {"Content-Type": "application/json"},
  //     body: jsonEncode({
  //       "selectedNumber": number,
  //     }),
  //   );
  // }

    static Future<void> sendBetList({
    required String userId,
    required List<BetModel> bets,
  }) async {
    await http.post(
      Uri.parse(
        "$baseUrl/select-number",
      ),
      headers: {
        "Content-Type":
            "application/json",
      },
      body: jsonEncode({
        "userId": userId,
        "bets": bets
            .map(
              (bet) =>
                  bet.toJson(),
            )
            .toList(),
      }),
    );
  }
}