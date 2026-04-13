class AdminProfileModel {
  final bool success;
  final AdminData? data;

  AdminProfileModel({required this.success, this.data});

  factory AdminProfileModel.fromJson(Map<String, dynamic> json) {
    return AdminProfileModel(
      success: json['success'] ?? false,
      data: json['data'] != null ? AdminData.fromJson(json['data']) : null,
    );
  }
}

class AdminData {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String supportEmail;
  final String createdAt;
  final String updatedAt;
  final String? templateId;
  final String? authKey;

  AdminData({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.supportEmail,
    required this.createdAt,
    required this.updatedAt,
    this.templateId,
    this.authKey
  });

  factory AdminData.fromJson(Map<String, dynamic> json) {
    return AdminData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      templateId: json['template_id'],
      authKey: json['auth_key'],
      supportEmail: json['support_email'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}
