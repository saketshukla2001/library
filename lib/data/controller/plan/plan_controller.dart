import 'package:flutter/material.dart';
import 'package:library_managment/data/model/plan/plan_model.dart';
import '../../service/plan/plan_service.dart';

class PlanController {
  final PlanService _planService = PlanService();

  Future<void> savePlans(
      BuildContext context,
      List<PlanModel> plans,
      ) async {
    if (plans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add at least one plan")),
      );
      return;
    }

    try {
      final planRequest = PlanRequest(subscriptionPlans: plans);
      final response = await _planService.createPlan(planRequest);

      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.message}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }


  /// update plan

  Future<bool> updatePlan(
      BuildContext context, {
        required int id,
        required PlanModel plan,
      }) async {
    try {
      final planRequest = PlanRequest(subscriptionPlans: [plan]);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Updating plan...")),
      );

      final response = await _planService.updatePlan(id, planRequest);

      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message)),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Update failed: ${response.message}")),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating plan: $e")),
      );
      return false;
    }
  }



}
