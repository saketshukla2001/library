class EmployeeModel {
  final int id;
  final String vendorName;
  final String email;
  final String mobileNumber;
  final String address;
  final String status;

  EmployeeModel({
    required this.id,
    required this.vendorName,
    required this.email,
    required this.mobileNumber,
    required this.address,
    required this.status,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'],
      vendorName: json['vendor_name'] ?? '',
      email: json['email'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
