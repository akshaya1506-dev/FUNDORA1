import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fundora/models/campaign.dart';
import 'package:fundora/services/api_service.dart';
import 'package:fundora/services/local_db_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('Campaign JSON round-trip works', () {
    const original = Campaign(
      id: 1,
      ownerId: 10,
      title: 'Clean Water',
      description: 'Rural school filters',
      goalAmountCents: 500000,
      raisedAmountCents: 125000,
    );

    final decoded = Campaign.fromJson(original.toJson());
    expect(decoded.id, 1);
    expect(decoded.ownerId, 10);
    expect(decoded.title, 'Clean Water');
    expect(decoded.goalAmountCents, 500000);
    expect(decoded.raisedAmountCents, 125000);
  });

  test('ApiService parses health, campaigns, and auth endpoints via http', () async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/health') {
        return http.Response(jsonEncode({'status': 'ok'}), 200);
      }
      if (request.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'status': 'authenticated',
            'token': 'demo-token',
            'user': {
              'id': 1,
              'full_name': 'Akshaya',
              'email': 'akshaya@fundora.local',
              'phone': '+919876543210',
            },
          }),
          200,
        );
      }
      if (request.url.path == '/api/auth/forgot-password') {
        return http.Response(
          jsonEncode({
            'status': 'reset_sent',
            'message': 'Password reset instructions sent to akshaya@fundora.local.',
          }),
          200,
        );
      }
      if (request.url.path == '/api/campaigns') {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'owner_id': 1,
              'title': 'Solar Lamps',
              'description': 'Rechargeable lamps',
              'goal_amount_cents': 200000,
              'raised_amount_cents': 45000,
              'currency': 'USD',
              'status': 'active',
              'created_at': '2026-12-30',
            },
          ]),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final api = ApiService(client: mockClient);
    final health = await api.checkHealth();
    expect(health['status'], 'ok');

    final auth = await api.login(
      email: 'akshaya@fundora.local',
      phone: '9876543210',
      password: 'Fundora@123',
    );
    expect(auth.user.fullName, 'Akshaya');
    expect(auth.user.phone, '+919876543210');

    final resetMsg = await api.forgotPassword(identifier: '+919876543210');
    expect(resetMsg, contains('Password reset instructions'));

    final campaigns = await api.fetchCampaigns();
    expect(campaigns, hasLength(1));
    expect(campaigns.first.title, 'Solar Lamps');
    api.dispose();
  });

  test('LocalDbService stores and reads campaigns via SQLite FFI', () async {
    LocalDbService.initializeFfiIfNeeded();
    final service = LocalDbService();
    await service.open(customPath: inMemoryDatabasePath);

    await service.upsertCampaigns(const [
      Campaign(
        id: 7,
        ownerId: 2,
        title: 'Community Lab',
        description: 'Laptops for workshops',
        goalAmountCents: 300000,
        raisedAmountCents: 300000,
        status: 'funded',
      ),
    ]);

    final rows = await service.getCampaigns();
    expect(rows, hasLength(1));
    expect(rows.first.title, 'Community Lab');
    expect(rows.first.status, 'funded');
    await service.close();
  });
}
