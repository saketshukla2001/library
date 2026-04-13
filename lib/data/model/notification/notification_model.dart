class NotificationModel {
  final int? id;
  final int? vendorId;
  final int? studentId;
  final String? title;
  final String? message;
  final int? isRead;
  final String? createdAt;
  final String? updatedAt;

  NotificationModel({
    this.id,
    this.vendorId,
    this.studentId,
    this.title,
    this.message,
    this.isRead,
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _parseInt(json['id']),
      vendorId: _parseInt(json['vendor_id']),
      studentId: _parseInt(json['student_id']),
      title: json['title']?.toString(),
      message: json['message']?.toString(),
      isRead: _parseInt(json['is_read']) ?? 0,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "vendor_id": vendorId,
      "student_id": studentId,
      "title": title,
      "message": message,
      "is_read": isRead,
      "created_at": createdAt,
      "updated_at": updatedAt,
    };
  }
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}