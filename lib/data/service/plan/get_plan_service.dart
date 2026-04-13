import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/plan/plan_response.dart';

class GetPlanService {
  final storage = GetStorage();

  /// 🔹 Fetch and flatten all plans from API
  Future<List<SubscriptionPlan>> fetchPlans() async {
    try {
      final token = storage.read('auth_token') ?? storage.read('token') ?? '';
      final uri = Uri.parse(AppConstat.plan);

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 GET => ${response.request?.url}');
      print('📥 Response: ${response.body}');

      if (response.statusCode != 200) {
        print('⚠️ fetchPlans failed with status: ${response.statusCode}');
        return [];
      }

      final decoded = json.decode(response.body);

      List<SubscriptionPlan> flatPlans = [];

      if (decoded is Map<String, dynamic> && decoded['data'] is List) {
        for (var item in decoded['data']) {
          if (item is Map<String, dynamic>) {
            final planObj = item['plan'];
            if (planObj is Map && planObj['subscription_plans'] is List) {
              for (var sp in planObj['subscription_plans']) {
                flatPlans.add(SubscriptionPlan.fromDynamic(sp));
              }
            }
          }
        }
      }

      print('✅ Plans fetched: ${flatPlans.length}');
      return flatPlans;
    } catch (e, st) {
      print('❌ Error in fetchPlans: $e\n$st');
      return [];
    }
  }
}
