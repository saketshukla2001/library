import 'package:library_managment/data/seat_locker/seat_model.dart';

class LockerModel {
  final int id;
  final int hallId;
  final int vendorId;
  final String lockerNumber;
  final bool isBooked;
  final int? studentId;

  LockerModel({
    required this.id,
    required this.hallId,
    required this.vendorId,
    required this.lockerNumber,
    required this.isBooked,
    this.studentId,
  });

  factory LockerModel.fromJson(Map<String, dynamic> json) {
    return LockerModel(
      id: safeInt(json['id']),
      hallId: safeInt(json['hall_id']),
      vendorId: safeInt(json['vendor_id']),
      lockerNumber: safeString(json['locker_number']),
      isBooked: safeBool(json['is_booked']),
      studentId: json['student_id'] == null
          ? null
          : safeInt(json['student_id']),
    );
  }
}