
class SeatModel {
  final int id;
  final int vendorId;
  final int hallId;
  final String seatName;
  final bool isOccupied;
  final String? expiryDate;

  SeatModel({
    required this.id,
    required this.vendorId,
    required this.hallId,
    required this.seatName,
    required this.isOccupied,
    this.expiryDate,
  });

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      id: safeInt(json['id']),
      vendorId: safeInt(json['vendor_id']),
      hallId: safeInt(json['hall_id']),
      seatName: safeString(json['seat_name']),
      isOccupied: safeBool(json['is_occupied']),
      expiryDate: json['expiry_date']?.toString(),
    );
  }
}







int safeInt(dynamic value, {int defaultValue = 0}) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? defaultValue;
  return defaultValue;
}

bool safeBool(dynamic value, {bool defaultValue = false}) {
  if (value == null) return defaultValue;
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) {
    return value == '1' || value.toLowerCase() == 'true';
  }
  return defaultValue;
}

String safeString(dynamic value, {String defaultValue = ''}) {
  if (value == null) return defaultValue;
  return value.toString();
}
