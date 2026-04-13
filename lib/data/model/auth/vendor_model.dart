class VendorModel {
  final int? id;
  final String fullName;
  final String libraryName;
  final String email;

  final String? vendorName;
  final String? mobileNumber;
  final String? address;
  final String? token;
  final bool? isVerified;

  VendorModel({
    this.id,
    required this.fullName,
    required this.libraryName,
    required this.email,
    this.vendorName,
    this.mobileNumber,
    this.address,
    this.token,
    this.isVerified,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: _toInt(json['id']),
      fullName: _toStr(json['full_name']),
      libraryName: _toStr(json['library_name']),
      email: _toStr(json['email']),
      vendorName: _nullableStr(json['vendor_name']),
      mobileNumber: _nullableStr(json['mobile_number']),
      address: _nullableStr(json['address']),
      token: _nullableStr(json['token']),
      isVerified: _toBool(json['is_verified']),
    );
  }

  /// ---------- SAFE CAST HELPERS ----------

  static String _toStr(dynamic value) {
    if (value == null) return "";
    return value.toString();
  }

  static String? _nullableStr(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool? _toBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return null;
  }
}
