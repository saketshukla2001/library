import 'dart:convert';

class PlanResponse {
  final bool success;
  final PlanData? data;

  PlanResponse({required this.success, this.data});

  factory PlanResponse.fromDynamic(dynamic json) {
    if (json == null) {
      return PlanResponse(success: false, data: null);
    }

    if (json is List) {
      final plan = Plan.fromDynamic(json);
      final planData = PlanData(
        id: null,
        vendorId: null,
        ac: null,
        nonac: null,
        type3: null,
        plan: plan,
        createdAt: null,
        updatedAt: null,
      );
      return PlanResponse(success: true, data: planData);
    }

    if (json is Map<String, dynamic>) {
      return PlanResponse(
        success: (json['success'] as bool?) ?? false,
        data: json['data'] != null ? PlanData.fromDynamic(json['data']) : null,
      );
    }

    return PlanResponse(success: false, data: null);
  }

  factory PlanResponse.fromJson(Map<String, dynamic> json) => PlanResponse.fromDynamic(json);
}

class PlanData {
  final int? id;
  final int? vendorId;
  final dynamic ac;
  final dynamic nonac;
  final dynamic type3;
  final Plan? plan;
  final String? createdAt;
  final String? updatedAt;

  PlanData({
    this.id,
    this.vendorId,
    this.ac,
    this.nonac,
    this.type3,
    this.plan,
    this.createdAt,
    this.updatedAt,
  });

  factory PlanData.fromDynamic(dynamic json) {
    if (json == null) return PlanData();

    if (json is List) {
      return PlanData(plan: Plan.fromDynamic(json));
    }

    return PlanData(
      id: _toInt(json['id']),
      vendorId: _toInt(json['vendor_id']),
      ac: json['ac'],
      nonac: json['nonac'],
      type3: json['type3'],
      plan: json['plan'] != null ? Plan.fromDynamic(json['plan']) : null,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }
}

class Plan {
  final List<SubscriptionPlan> subscriptionPlans;

  Plan({required this.subscriptionPlans});

  factory Plan.fromDynamic(dynamic json) {
    if (json is List) {
      return Plan(
        subscriptionPlans: json
            .map<SubscriptionPlan>((e) => SubscriptionPlan.fromDynamic(e))
            .toList(),
      );
    }

    if (json is Map<String, dynamic>) {
      final sp = json['subscription_plans'];
      if (sp is List) {
        return Plan(
          subscriptionPlans: sp
              .map<SubscriptionPlan>((e) => SubscriptionPlan.fromDynamic(e))
              .toList(),
        );
      }
    }

    return Plan(subscriptionPlans: []);
  }
}

class SubscriptionPlan {
  final String name;
  final int price;

  SubscriptionPlan({required this.name, required this.price});

  factory SubscriptionPlan.fromDynamic(dynamic json) {
    if (json == null) return SubscriptionPlan(name: '', price: 0);

    if (json is Map<String, dynamic>) {
      return SubscriptionPlan(
        name: json['name']?.toString() ?? '',
        price: _toInt(json['price']) ?? 0,
      );
    }

    if (json is String) {
      return SubscriptionPlan(name: json, price: 0);
    }

    return SubscriptionPlan(name: '', price: 0);
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }
}
