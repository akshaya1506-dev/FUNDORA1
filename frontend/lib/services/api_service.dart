import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/campaign.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.communityName = '',
    this.communityRole = 'member',
    this.city = '',
  });

  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String communityName;
  final String communityRole;
  final String city;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fullName: (json['full_name'] as String?) ?? 'FUNDORA Member',
      email: (json['email'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      communityName: (json['community_name'] as String?) ?? '',
      communityRole: (json['community_role'] as String?) ?? 'member',
      city: (json['city'] as String?) ?? '',
    );
  }
}

class AuthResult {
  const AuthResult({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUser user;
}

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

  Future<AuthResult> login({
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedPhone = phone.trim().isEmpty
        ? ''
        : (phone.trim().startsWith('+91')
            ? phone.trim()
            : '+91${phone.trim()}');

    final response = await _client.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'phone': normalizedPhone,
        'identifier': email.trim().isNotEmpty ? email.trim() : normalizedPhone,
        'password': password,
      }),
    );

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(
        (decoded['error'] as String?) ?? 'Login failed (${response.statusCode})',
      );
    }

    return AuthResult(
      token: (decoded['token'] as String?) ?? '',
      user: AuthUser.fromJson(decoded['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String communityName,
    required String communityRole,
    required String city,
  }) async {
    final normalizedPhone = phone.trim().startsWith('+91')
        ? phone.trim()
        : '+91${phone.trim()}';

    final response = await _client.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName.trim(),
        'email': email.trim(),
        'phone': normalizedPhone,
        'password': password,
        'community_name': communityName.trim(),
        'community_role': communityRole,
        'city': city.trim(),
      }),
    );

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 201) {
      throw Exception(
        (decoded['error'] as String?) ??
            'Registration failed (${response.statusCode})',
      );
    }

    return AuthUser.fromJson(decoded['user'] as Map<String, dynamic>);
  }

  Future<String> forgotPassword({required String identifier}) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/api/auth/forgot-password'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': identifier.trim()}),
    );

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw Exception(
        (decoded['error'] as String?) ??
            'Could not send reset link (${response.statusCode})',
      );
    }

    return (decoded['message'] as String?) ??
        'Password reset instructions sent.';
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
