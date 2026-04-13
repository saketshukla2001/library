import 'dart:convert';

class StudentModel {
  final int? id;
  final int? vendorId;
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? gender;
  final String? enrollmentDate;
  final String? expiryDate;
  final String? totalAmount;
  final String? paidAmount;
  final String? paymentStatus;
  final int? hallId;
  final int? seatId;
  final int? lockerId;

  final SeatModel? seat;
  final LockerModel? locker;
  final HallModel? hall;

  final String? profileImage;
  final String? idName;
  final String? idImage;
  final String? subscriptionName;
  final String? dob;
  final String? alterPhone;
  final String? parentPhone;

  StudentModel({
    this.id,
    this.vendorId,
    this.name,
    this.email,
    this.phone,
    this.address,
    this.gender,
    this.enrollmentDate,
    this.expiryDate,
    this.totalAmount,
    this.paidAmount,
    this.paymentStatus,
    this.hallId,
    this.seatId,
    this.lockerId,
    this.seat,
    this.locker,
    this.hall,
    this.profileImage,
    this.idName,
    this.idImage,
    this.subscriptionName,
    this.dob,
    this.alterPhone,
    this.parentPhone,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    int? _toInt(dynamic v) =>
        v == null ? null : int.tryParse(v.toString());

    String? _toStr(dynamic v) => v?.toString();

    return StudentModel(
      id: _toInt(json['id']),
      vendorId: _toInt(json['vendor_id']),
      name: _toStr(json['name']),
      email: _toStr(json['email']),
      phone: _toStr(json['phone']),
      address: _toStr(json['address']),
      gender: _toStr(json['gender']),
      enrollmentDate: _toStr(json['enrollment_date']),
      expiryDate: _toStr(json['expiry_date']),
      totalAmount: _toStr(json['total_amount']),
      paidAmount: _toStr(json['paid_amount']),
      paymentStatus: _toStr(json['payment_status']),
      hallId: _toInt(json['hall_id']),
      seatId: _toInt(json['seat_id']),
      lockerId: _toInt(json['locker_id']),

      seat: json['seat'] != null
          ? SeatModel.fromJson(json['seat'])
          : null,
      locker: json['locker'] != null
          ? LockerModel.fromJson(json['locker'])
          : null,
      hall: json['hall'] != null
          ? HallModel.fromJson(json['hall'])
          : null,

      profileImage: _toStr(json['profile_image']),
      idName: _toStr(json['id_name']),
      idImage: _toStr(json['id_image']),
      subscriptionName: _toStr(json['subscription_name']),
      dob: _toStr(json['dob']),
      alterPhone: _toStr(json['alterphone']),
      parentPhone: _toStr(json['parent_phone']),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "vendor_id": vendorId,
    "name": name,
    "email": email,
    "phone": phone,
    "address": address,
    "gender": gender,
    "enrollment_date": enrollmentDate,
    "expiry_date": expiryDate,
    "total_amount": totalAmount,
    "paid_amount": paidAmount,
    "payment_status": paymentStatus,
    "hall_id": hallId,
    "seat_id": seatId,
    "locker_id": lockerId,
    "seat": seat?.toJson(),
    "locker": locker?.toJson(),
    "hall": hall?.toJson(),
    "profile_image": profileImage,
    "id_name": idName,
    "id_image": idImage,
    "subscription_name": subscriptionName,
    "dob": dob,
    "alterphone": alterPhone,
    "parent_phone": parentPhone,
  };

  @override
  String toString() => jsonEncode(toJson());
}

class SeatModel {
  final int? id;
  final int? hallId;
  final String? seatName;
  final bool? isOccupied;

  SeatModel({
    this.id,
    this.hallId,
    this.seatName,
    this.isOccupied,
  });

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      id: int.tryParse(json['id'].toString()),
      hallId: int.tryParse(json['hall_id'].toString()),
      seatName: json['seat_name'],
      isOccupied: json['is_occupied'] == true ||
          json['is_occupied'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "hall_id": hallId,
    "seat_name": seatName,
    "is_occupied": isOccupied,
  };
}

class LockerModel {
  final int? id;
  final int? hallId;
  final String? lockerNumber;
  final bool? isBooked;

  LockerModel({
    this.id,
    this.hallId,
    this.lockerNumber,
    this.isBooked,
  });

  factory LockerModel.fromJson(Map<String, dynamic> json) {
    return LockerModel(
      id: int.tryParse(json['id'].toString()),
      hallId: int.tryParse(json['hall_id'].toString()),
      lockerNumber: json['locker_number'],
      isBooked: json['is_booked'] == true ||
          json['is_booked'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "hall_id": hallId,
    "locker_number": lockerNumber,
    "is_booked": isBooked,
  };
}


class HallModel {
  final int? id;
  final String? hallName;
  final String? type;

  HallModel({
    this.id,
    this.hallName,
    this.type,
  });

  factory HallModel.fromJson(Map<String, dynamic> json) {
    return HallModel(
      id: int.tryParse(json['id'].toString()),
      hallName: json['hall_name'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "hall_name": hallName,
    "type": type,
  };
}

