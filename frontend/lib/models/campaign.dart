import 'package:json_annotation/json_annotation.dart';

@JsonSerializable()
class Campaign {
  const Campaign({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.goalAmountCents,
    required this.raisedAmountCents,
    this.currency = 'USD',
    this.status = 'active',
    this.createdAt = '',
  });

  final int id;
  @JsonKey(name: 'owner_id')
  final int ownerId;
  final String title;
  final String description;
  @JsonKey(name: 'goal_amount_cents')
  final int goalAmountCents;
  @JsonKey(name: 'raised_amount_cents')
  final int raisedAmountCents;
  final String currency;
  final String status;
  @JsonKey(name: 'created_at')
  final String createdAt;

  factory Campaign.fromJson(Map<String, dynamic> json) {
    return Campaign(
      id: (json['id'] as num).toInt(),
      ownerId: (json['owner_id'] as num).toInt(),
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      goalAmountCents: (json['goal_amount_cents'] as num).toInt(),
      raisedAmountCents: (json['raised_amount_cents'] as num).toInt(),
      currency: (json['currency'] as String?) ?? 'USD',
      status: (json['status'] as String?) ?? 'active',
      createdAt: (json['created_at'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': description,
      'goal_amount_cents': goalAmountCents,
      'raised_amount_cents': raisedAmountCents,
      'currency': currency,
      'status': status,
      'created_at': createdAt,
    };
  }
}
