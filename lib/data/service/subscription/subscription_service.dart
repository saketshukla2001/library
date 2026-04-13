import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:library_managment/utils/app_constant.dart';
import '../../model/subscription/subscription_model.dart';

class SubscriptionService {
  final GetStorage _storage = GetStorage();

  /// 🧾 Common headers with token
  Map<String, String> get _headers {
    final token = _storage.read('auth_token');
    final headers = {'Content-Type': 'application/json'};
    if (token != null && token.toString().isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// 🟢 Get all subscription types
  Future<List<SubscriptionType>> getAll() async {
    final url = Uri.parse('${AppConstat.subscription}');
    print('📡 GET ALL -> $url');

    final response = await http.get(url, headers: _headers);

    print('📩 Status: ${response.statusCode}');
    print('📦 Body: ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List list = data['data'] ?? [];
      return list.map((e) => SubscriptionType.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch subscriptions: ${response.statusCode}');
    }
  }

  /// 🟢 Get single subscription by ID
  Future<SubscriptionType> getById(int id) async {
    final url = Uri.parse('${AppConstat.subscription}/$id');
    print('📡 GET SINGLE -> $url');

    final response = await http.get(url, headers: _headers);

    print('📩 Status: ${response.statusCode}');
    print('📦 Body: ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return SubscriptionType.fromJson(data);
    } else {
      throw Exception('Failed to fetch subscription: ${response.statusCode}');
    }
  }
}
