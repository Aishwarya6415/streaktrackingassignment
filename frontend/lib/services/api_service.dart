import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

const API_BASE = 'http://localhost:3000';

class Api {
  static Future<Map<String, dynamic>> getStreak() async {
    final r = await http.get(Uri.parse('$API_BASE/streak'));
    if (r.statusCode != 200) throw Exception('GET /streak failed');
    return json.decode(r.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> checkIn() async {
    final r = await http.post(Uri.parse('$API_BASE/check-in'));
    if (r.statusCode != 200) throw Exception('POST /check-in failed');
    return json.decode(r.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getMissedDays() async {
    final r = await http.get(Uri.parse('$API_BASE/missed-days'));
    if (r.statusCode != 200) throw Exception('GET /missed-days failed');
    return json.decode(r.body) as Map<String, dynamic>;
  }
}