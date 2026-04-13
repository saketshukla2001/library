class PlanModel {
  final String name;
  final double price;

  PlanModel({required this.name, required this.price});

  Map<String, dynamic> toJson() => {
    "name": name,
    "price": price,
  };

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      name: json['name'],
      price: (json['price'] as num).toDouble(),
    );
  }
}

class PlanRequest {
  final List<PlanModel> subscriptionPlans;

  PlanRequest({required this.subscriptionPlans});

  Map<String, dynamic> toJson() => {
    "plan": {
      "subscription_plans":
      subscriptionPlans.map((p) => p?.toJson()).toList(),
    }
  };
}

class PlanResponse {
  final bool success;
  final String message;

  PlanResponse({required this.success, required this.message});

  factory PlanResponse.fromJson(Map<String, dynamic> json) {
    return PlanResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
