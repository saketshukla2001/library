import 'dart:convert';

DashboardData dashboardDataFromJson(String str) =>
    DashboardData.fromJson(json.decode(str));

class DashboardData {
  final bool success;

  final DashboardSummary reports;

  final List<dynamic> expiringSoon;
  final List<dynamic> expiredStudents;

  DashboardData({
    required this.success,
    required this.reports,
    required this.expiringSoon,
    required this.expiredStudents,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      success: json['success'] == true,
      reports: DashboardSummary.fromJson(json['summary'] ?? {}),
      expiringSoon: (json['expiring_soon'] as List?) ?? const [],
      expiredStudents: (json['expired_students'] as List?) ?? const [],
    );
  }
}

class DashboardSummary {
  final int totalSeats;
  final int activeStudents;
  final int inactiveStudents;
  final int vacantSeats;
  final int expiringSoonCount;
  final int expiredCount;
  final int totalLockers;
  final int bookedLockers;
  final int availableLockers;
  final int? feePendingStudnetCount;

  DashboardSummary({
    required this.totalSeats,
    required this.activeStudents,
    required this.inactiveStudents,
    required this.vacantSeats,
    required this.expiringSoonCount,
    required this.expiredCount,
    required this.totalLockers,
    required this.bookedLockers,
    required this.availableLockers,
    this.feePendingStudnetCount
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    int _toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return DashboardSummary(
      totalSeats: _toInt(json['total_seats']),
      activeStudents: _toInt(json['active_students']),
      inactiveStudents: _toInt(json['inactive_students']),
      vacantSeats: _toInt(json['vacant_seats']),
      expiringSoonCount: _toInt(json['expiring_soon_count']),
      expiredCount: _toInt(json['expired_count']),
      feePendingStudnetCount: _toInt(json['pending_fee_count']),
      totalLockers: _toInt(json['total_lockers']),
      bookedLockers: _toInt(json['booked_lockers']),
      availableLockers: _toInt(json['available_lockers']),
    );
  }
}
