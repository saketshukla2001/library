
class StudentModel {
  final int? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? subscriptionName;

  StudentModel({this.id, this.name, this.email, this.phone, this.subscriptionName});

  factory StudentModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return StudentModel();
    return StudentModel(
      id: json['id'] is int ? json['id'] : (json['id'] is String ? int.tryParse(json['id']) : null),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      subscriptionName: json['subscription_name']?.toString(),
    );
  }
}

class LockerModel {
  final int? id;
  final int? hallId;
  final String? code;
  final String? status;
  final List<String>? meta;

  LockerModel({this.id, this.hallId, this.code, this.status, this.meta});

  factory LockerModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LockerModel();
    final metaRaw = json['meta'];
    List<String>? metaList;
    if (metaRaw is List) {
      metaList = metaRaw.map((e) => e.toString()).toList();
    } else if (metaRaw is String) {
      try {
        metaList = [metaRaw];
      } catch (_) {
        metaList = [metaRaw];
      }
    }
    return LockerModel(
      id: json['id'] is int ? json['id'] : (json['id'] is String ? int.tryParse(json['id']) : null),
      hallId: json['hall_id'] is int ? json['hall_id'] : (json['hall_id'] is String ? int.tryParse(json['hall_id']) : null),
      code: json['code']?.toString(),
      status: json['status']?.toString(),
      meta: metaList,
    );
  }
}

class HallModel {
  final int? id;
  final String? hallName;
  final int? totalSeats;
  final String? type;
  final String? facilities;

  HallModel({this.id, this.hallName, this.totalSeats, this.type, this.facilities});

  factory HallModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return HallModel();
    return HallModel(
      id: json['id'] is int ? json['id'] : (json['id'] is String ? int.tryParse(json['id']) : null),
      hallName: json['hall_name']?.toString(),
      totalSeats: json['total_seats'] is int ? json['total_seats'] : (json['total_seats'] is String ? int.tryParse(json['total_seats']) : null),
      type: json['type']?.toString(),
      facilities: json['facilities']?.toString(),
    );
  }
}

class PlanSubscriptionItem {
  final String? name;
  final double? price;

  PlanSubscriptionItem({this.name, this.price});
  factory PlanSubscriptionItem.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PlanSubscriptionItem();
    double? price;
    final p = json['price'];
    if (p is num) price = p.toDouble();
    else if (p is String) price = double.tryParse(p);
    return PlanSubscriptionItem(
      name: json['name']?.toString(),
      price: price ?? 0.0,
    );
  }
}

class PlanGroupModel {
  final int? id;
  final List<PlanSubscriptionItem>? subscriptionPlans;
  final String? rawPlan;

  PlanGroupModel({this.id, this.subscriptionPlans, this.rawPlan});

  factory PlanGroupModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PlanGroupModel();
    final plan = json['plan'];
    List<PlanSubscriptionItem>? sub;
    String? raw;
    if (plan is Map && plan['subscription_plans'] is List) {
      sub = (plan['subscription_plans'] as List)
          .map((e) => PlanSubscriptionItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else if (plan is String) {
      raw = plan;
    }
    return PlanGroupModel(
      id: json['id'] is int ? json['id'] : (json['id'] is String ? int.tryParse(json['id']) : null),
      subscriptionPlans: sub,
      rawPlan: raw,
    );
  }
}

class LockerAssignmentModel {
  final int? id;
  final int? studentId;
  final int? planId;
  final int? hallId;
  final int? lockerId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? fee;
  final String? paymentStatus;
  final String? status;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? planName;
  final String? vendorId;

  final StudentModel? student;
  final LockerModel? locker;
  final HallModel? hall;
  final PlanGroupModel? plan;

  LockerAssignmentModel({
    this.id,
    this.studentId,
    this.planId,
    this.hallId,
    this.lockerId,
    this.startDate,
    this.endDate,
    this.fee,
    this.paymentStatus,
    this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.student,
    this.locker,
    this.hall,
    this.plan,
    this.planName,
    this.vendorId
  });

  factory LockerAssignmentModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LockerAssignmentModel();

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    String? parseFee(dynamic v) {
      if (v == null) return null;
      if (v is String && v.trim().isNotEmpty) return v;
      if (v is num) return v.toString();
      return v.toString();
    }

    return LockerAssignmentModel(
      id: json['id'] is int ? json['id'] : (json['id'] is String ? int.tryParse(json['id']) : null),
      studentId: json['student_id'] is int ? json['student_id'] : (json['student_id'] is String ? int.tryParse(json['student_id']) : null),
      planId: json['plan_id'] is int ? json['plan_id'] : (json['plan_id'] is String ? int.tryParse(json['plan_id']) : null),
      hallId: json['hall_id'] is int ? json['hall_id'] : (json['hall_id'] is String ? int.tryParse(json['hall_id']) : null),
      lockerId: json['locker_id'] is int ? json['locker_id'] : (json['locker_id'] is String ? int.tryParse(json['locker_id']) : null),
      startDate: parseDate(json['start_date']),
      endDate: parseDate(json['end_date']),
      fee: parseFee(json['fee']),
      paymentStatus: json['payment_status']?.toString(),
      status: json['status']?.toString(),
      notes: json['notes']?.toString(),
      vendorId: json['vendor_id'].toString(),
      planName: json['plan_name']?.toString(),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      student: json['student'] is Map ? StudentModel.fromJson(Map<String, dynamic>.from(json['student'])) : null,
      locker: json['locker'] is Map ? LockerModel.fromJson(Map<String, dynamic>.from(json['locker'])) : null,
      hall: json['hall'] is Map ? HallModel.fromJson(Map<String, dynamic>.from(json['hall'])) : null,
      plan: json['plan'] is Map ? PlanGroupModel.fromJson(Map<String, dynamic>.from(json['plan'])) : null,
    );
  }

  double? get feeAsDouble {
    if (fee == null) return null;
    return double.tryParse(fee!.replaceAll(',', ''));
  }
}
