import 'dart:convert';

class SubscriptionType {
  final int id;
  final String title;
  final String amount;        // always keep as String for UI
  final int numberOfDays;
  final String? description;
  final bool isFree;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SubscriptionType({
    required this.id,
    required this.title,
    required this.amount,
    required this.numberOfDays,
    this.description,
    required this.isFree,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  /// 🔧 Safe parsers
  static int _toInt(dynamic v, {int def = 0}) {
    if (v == null) return def;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? def;
    return def;
  }

  static String _toStringVal(dynamic v, {String def = ''}) {
    if (v == null) return def;
    return v.toString();
  }

  static bool _toBool(dynamic v, {bool def = false}) {
    if (v == null) return def;
    if (v is bool) return v;
    if (v is int) return v == 1;
    if (v is String) {
      if (v == '1' || v.toLowerCase() == 'true') return true;
      if (v == '0' || v.toLowerCase() == 'false') return false;
    }
    return def;
  }

  static DateTime? _toDate(dynamic v) {
    if (v == null) return null;
    try {
      return DateTime.parse(v.toString());
    } catch (_) {
      return null;
    }
  }

  factory SubscriptionType.fromJson(Map<String, dynamic> json) {
    return SubscriptionType(
      id: _toInt(json['id']),
      title: _toStringVal(json['title']),
      amount: _toStringVal(json['amount'], def: '0.00'),
      numberOfDays: _toInt(json['number_of_days']),
      description: json['description']?.toString(),
      isFree: _toBool(json['is_free']),
      isActive: _toBool(json['is_active']),
      createdAt: _toDate(json['created_at']),
      updatedAt: _toDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'number_of_days': numberOfDays,
      'description': description,
      'is_free': isFree ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() => jsonEncode(toJson());
}