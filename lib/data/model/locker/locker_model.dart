import 'dart:convert';

class Hall {
  final int id;
  final int vendorId;
  final String hallName;
  final int totalSeats;
  final String type;
  final List<String> facilities;
  final DateTime createdAt;
  final DateTime updatedAt;

  Hall({
    required this.id,
    required this.vendorId,
    required this.hallName,
    required this.totalSeats,
    required this.type,
    required this.facilities,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Hall.fromJson(Map<String, dynamic> json) {
    List<String> facilitiesList = [];
    final facilitiesRaw = json['facilities'];
    if (facilitiesRaw is String) {
      try {
        final parsed = jsonDecode(facilitiesRaw);
        facilitiesList = List<String>.from(parsed);
      } catch (_) {
        facilitiesList = [];
      }
    } else if (facilitiesRaw is List) {
      facilitiesList = List<String>.from(facilitiesRaw);
    }

    return Hall(
      id: json['id'],
      vendorId: json['vendor_id'],
      hallName: json['hall_name'] ?? '',
      totalSeats: json['total_seats'] ?? 0,
      type: json['type'] ?? '',
      facilities: facilitiesList,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'vendor_id': vendorId,
    'hall_name': hallName,
    'total_seats': totalSeats,
    'type': type,
    'facilities': jsonEncode(facilities),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

class Locker {
  final int id;
  final int hallId;
  final String code;
  final String? vendorId;
  final String status;
  final List<String>? meta;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Hall? hall;

  Locker({
    required this.id,
    required this.hallId,
    required this.code,
    required this.status,
    this.meta,
    this.createdAt,
    this.updatedAt,
    this.hall,
    this.vendorId,
  });

  static int _parseInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is String) {
      return int.tryParse(v) ?? fallback;
    }
    if (v is double) return v.toInt();
    return fallback;
  }

  static String _parseString(dynamic v, {String fallback = ''}) {
    if (v == null) return fallback;
    return v.toString();
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    try {
      return DateTime.parse(v.toString());
    } catch (_) {
      return null;
    }
  }

  static List<String>? _parseMeta(dynamic m) {
    if (m == null) return null;

    if (m is List) {
      try {
        return m.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
      } catch (_) {
        return null;
      }
    }

    if (m is String) {
      final trimmed = m.trim();
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return decoded.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
        }
      } catch (_) {
        return trimmed.isEmpty ? null : [trimmed];
      }
    }

    if (m is Map) {
      try {
        return m.values.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
      } catch (_) {
        return null;
      }
    }

    return [m.toString()];
  }

  factory Locker.fromJson(Map<String, dynamic> json) {
    return Locker(
      id: _parseInt(json['id']),
      hallId: _parseInt(json['hall_id']),
      code: _parseString(json['code']),
      status: _parseString(json['status']),
      vendorId: json.containsKey('vendor_id') && json['vendor_id'] != null ? _parseString(json['vendor_id']) : null,
      meta: _parseMeta(json['meta']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      hall: json['hall'] is Map ? Hall.fromJson(Map<String, dynamic>.from(json['hall'])) : null,
    );
  }

  Map<String, dynamic> toJsonForCreate() {
    return {
      'hall_id': hallId,
      'code': code,
      'status': status,
      'meta': meta,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hall_id': hallId,
      'code': code,
      'status': status,
      'vendor_id': vendorId,
      'meta': meta,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'hall': hall?.toJson(),
    };
  }
}
