import 'dart:convert';

class CreateHallModel {
  final int id;
  final String hallName;
  final int totalSeats;
  final int totalLocker;
  final String lockerPrefix;
  final String type;
  final List<String> facilities;
  final int vendorId;
  final String createdAt;
  final String updatedAt;

  CreateHallModel({
    required this.id,
    required this.hallName,
    required this.totalSeats,
    required this.totalLocker,
    required this.lockerPrefix,
    required this.type,
    required this.facilities,
    required this.vendorId,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 🔥 SAFE FROM JSON
  factory CreateHallModel.fromJson(Map<String, dynamic> json) {
    return CreateHallModel(
      id: _toInt(json['id']),
      hallName: _toStr(json['hall_name']),
      totalSeats: _toInt(json['total_seats']),
     // totalLocker: _toInt(json['total_lockers']),
      totalLocker: _toInt(json['total_lockers_count']),
      lockerPrefix: _toStr(json['locker_prefix'], defaultValue: "L"),
      type: _toStr(json['type']),
      facilities: _parseFacilities(json['facilities']),
      vendorId: _toInt(json['vendor_id']),
      createdAt: _toStr(json['created_at']),
      updatedAt: _toStr(json['updated_at']),
    );
  }

  /// 🔁 TO JSON (API SAFE)
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "hall_name": hallName,
      "total_seats": totalSeats,
      "total_lockers": totalLocker,
      "locker_prefix": lockerPrefix,
      "type": type,
      "facilities": facilities,
      "vendor_id": vendorId,
      "created_at": createdAt,
      "updated_at": updatedAt,
    };
  }

  // =======================
  // 🔧 HELPERS (BULLETPROOF)
  // =======================

  /// ✅ Handles int, double, string, null
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ??
          double.tryParse(value)?.toInt() ??
          0;
    }
    return 0;
  }

  /// ✅ Handles null, int, double, string
  static String _toStr(dynamic value, {String defaultValue = ""}) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  /// ✅ Handles List | JSON string | comma string | null
  static List<String> _parseFacilities(dynamic f) {
    if (f == null) return [];

    if (f is List) {
      return f
          .map((e) => e?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }

    if (f is String) {
      // JSON encoded list
      try {
        final decoded = jsonDecode(f);
        if (decoded is List) {
          return decoded
              .map((e) => e?.toString() ?? '')
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } catch (_) {}

      // comma separated
      if (f.contains(',')) {
        return f
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }

      return f.isNotEmpty ? [f] : [];
    }

    return [];
  }
}
