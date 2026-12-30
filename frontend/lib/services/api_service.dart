import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/campaign.dart';

class ApiService {
  ApiService({
    this.baseUrl = 'http://127.0.0.1:8080',
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<Map<String, dynamic>> checkHealth() async {
    final response = await _client.get(Uri.parse('$baseUrl/health'));
    if (response.statusCode != 200) {
      throw Exception('Health check failed (${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Campaign>> fetchCampaigns() async {
    final response = await _client.get(Uri.parse('$baseUrl/api/campaigns'));
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch campaigns (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Campaign.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
