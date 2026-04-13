class LoginModel {
  final int id;
  final String? fullName;
  final String? libraryName;
  final String? vendorName;
  final String? company;
  final String? phoneNumber;
  final String? mobileNumber;
  final String? email;
  final String? hall;
  final String? floor;
  final String? seat;
  final String? address;
  final String? createdAt;
  final String? updatedAt;

  LoginModel({
    required this.id,
    this.fullName,
    this.libraryName,
    this.vendorName,
    this.company,
    this.phoneNumber,
    this.mobileNumber,
    this.email,
    this.hall,
    this.floor,
    this.seat,
    this.address,
    this.createdAt,
    this.updatedAt,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      id: json['id'],
      fullName: json['full_name'],
      libraryName: json['library_name'],
      vendorName: json['vendor_name'],
      company: json['company'],
      phoneNumber: json['phone_number'],
      mobileNumber: json['mobile_number'],
      email: json['email'],
      hall: json['hall'],
      floor: json['floor'],
      seat: json['seat'],
      address: json['address'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
