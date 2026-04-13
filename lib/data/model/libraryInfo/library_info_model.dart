class LibraryInfoModel {
  final int id;
  final String libraryName;
  final String startTime;
  final String endTime;
  final String address;
  final String city;
  final String locality;
  final String state;
  final String pincode;
  final String? logo;
  final String? photo;
  final String? qr1;
  final String? qr2;
  final String code;
  final VendorModel? vendor;

  LibraryInfoModel({
    required this.id,
    required this.libraryName,
    required this.startTime,
    required this.endTime,
    required this.address,
    required this.city,
    required this.locality,
    required this.state,
    required this.pincode,
    this.logo,
    this.photo,
    this.qr1,
    this.qr2,
    required this.code,
    this.vendor,
  });

  static int _toInt(dynamic v, {int def = 0}) {
    if (v == null) return def;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? def;
    return def;
  }

  static String _toStr(dynamic v, {String def = ''}) {
    if (v == null) return def;
    return v.toString();
  }

  factory LibraryInfoModel.fromJson(Map<String, dynamic> json) {
    return LibraryInfoModel(
      id: _toInt(json['id']),
      libraryName: _toStr(json['library_name']),
      startTime: _toStr(json['start_time']),
      endTime: _toStr(json['end_time']),
      address: _toStr(json['address']),
      city: _toStr(json['city']),
      locality: _toStr(json['locality']),
      state: _toStr(json['state']),
      pincode: _toStr(json['pincode']),
      logo: json['logo']?.toString(),
      photo: json['photo']?.toString(),
      qr1: json['qr1']?.toString(),
      qr2: json['qr2']?.toString(),
      code: _toStr(json['code']),
      vendor: json['vendor'] != null
          ? VendorModel.fromJson(json['vendor'] as Map<String, dynamic>)
          : null,
    );
  }
}

class VendorModel {
  final int id;
  final String vendorName;
  final String company;
  final String phoneNumber;
  final String email;
  final String address;
  final String status;
  final String role;
  final String? subscriptionId;
  final DateTime? subscriptionStartedAt;
  final DateTime? subscriptionExpiryAt;
  final String fullName;
  final String libraryName;
  final String mobileNumber;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final SubscriptionModel? subscription;

  VendorModel({
    required this.id,
    required this.vendorName,
    required this.company,
    required this.phoneNumber,
    required this.email,
    required this.address,
    required this.status,
    required this.role,
    this.subscriptionId,
    this.subscriptionStartedAt,
    this.subscriptionExpiryAt,
    required this.fullName,
    required this.libraryName,
    required this.mobileNumber,
    this.createdAt,
    this.updatedAt,
    this.subscription,
  });

  static int _toInt(dynamic v, {int def = 0}) {
    if (v == null) return def;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? def;
    return def;
  }

  static String _toStr(dynamic v, {String def = ''}) {
    if (v == null) return def;
    return v.toString();
  }

  static DateTime? _toDate(dynamic v) {
    if (v == null) return null;
    try {
      return DateTime.parse(v.toString());
    } catch (_) {
      return null;
    }
  }

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: _toInt(json['id']),
      vendorName: _toStr(json['vendor_name']),
      company: _toStr(json['company']),
      phoneNumber: _toStr(json['phone_number']),
      email: _toStr(json['email']),
      address: _toStr(json['address']),
      status: _toStr(json['status']),
      role: _toStr(json['role']),
      subscriptionId: json['subscription_id']?.toString(),
      subscriptionStartedAt: _toDate(json['subscription_started_at']),
      subscriptionExpiryAt: _toDate(json['subscription_expiry_at']),
      fullName: _toStr(json['full_name']),
      libraryName: _toStr(json['library_name']),
      mobileNumber: _toStr(json['mobile_number']),
      createdAt: _toDate(json['created_at']),
      updatedAt: _toDate(json['updated_at']),
      subscription: json['subscription'] != null
          ? SubscriptionModel.fromJson(json['subscription'] as Map<String, dynamic>)
          : null,
    );
  }
}

class SubscriptionModel {
  final int id;
  final String title;
  final String amount;
  final int numberOfDays;
  final String? description;
  final bool isFree;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SubscriptionModel({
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

  static int _toInt(dynamic v, {int def = 0}) {
    if (v == null) return def;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? def;
    return def;
  }

  static String _toStr(dynamic v, {String def = ''}) {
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

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: _toInt(json['id']),
      title: _toStr(json['title']),
      amount: _toStr(json['amount'], def: '0.00'),
      numberOfDays: _toInt(json['number_of_days']),
      description: json['description']?.toString(),
      isFree: _toBool(json['is_free']),
      isActive: _toBool(json['is_active']),
      createdAt: _toDate(json['created_at']),
      updatedAt: _toDate(json['updated_at']),
    );
  }
}