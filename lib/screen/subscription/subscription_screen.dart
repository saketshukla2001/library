import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/admin/admin_controller.dart';
import 'package:library_managment/shimmer/subscription_shimmer.dart';
import 'package:library_managment/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/controller/subscription/subscription_controller.dart';
import '../../data/model/subscription/subscription_model.dart';

class SubscriptionScreen extends StatelessWidget {
  SubscriptionScreen({Key? key}) : super(key: key);

  final SubscriptionController ctrl = Get.put(SubscriptionController());

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }

  Future<void> openWhatsApp(String phone) async {
    final message = "Hello Support, I need help to update my plan";

    // 👉 ensure number clean ho (space / + hata do)
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');

    final url =
        "https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "WhatsApp not installed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryColor,
        title:
            const Text('Subscriptions', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: () => ctrl.refresh(),
            tooltip: 'Refresh',
          )
        ],
      ),
      body: Obx(() {
        if (ctrl.isLoading.value && ctrl.items.isEmpty) {
          return const Center(child: SubscriptionShimmer());
        }

        if (ctrl.error.value != null && ctrl.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${ctrl.error.value}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                      onPressed: ctrl.fetchAll, child: const Text('Retry')),
                ],
              ),
            ),
          );
        }

        if (ctrl.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: ctrl.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Icon(Icons.subscriptions_outlined,
                    size: 72, color: Colors.grey),
                SizedBox(height: 12),
                Center(
                    child: Text('No subscriptions found',
                        style: TextStyle(fontSize: 16))),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: ctrl.refresh,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: ctrl.items.length,
            itemBuilder: (context, index) {
              final SubscriptionType s = ctrl.items[index];
              return _SubscriptionCard(
                s: s,
                onTap: () {
                  ctrl.select(s);
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => _buildBottomSheet(context, s),
                  );
                },
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildBottomSheet(BuildContext context, SubscriptionType s) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(s.title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              _Chip(text: '₹ ${s.amount}', color: Colors.green),
              const SizedBox(width: 8),
              _Chip(text: '${s.numberOfDays} days', color: Colors.blue),
            ],
          ),
          const SizedBox(height: 12),
          if (s.description != null && s.description!.isNotEmpty)
            Text(s.description!, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 12),
          if (s.createdAt != null)
            Text(
              'Created: ${_formatDate(s.createdAt!.toIso8601String())}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close')),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final AdminController adminController = Get.find();

                  // 🔥 API call (correct function)
                  await adminController.fetchAdminProfile();

                  final admin = adminController.adminData.value;

                  print("ADMIN DATA: $admin");

                  final phone =
                      admin?.phone ?? "";

                  print("PHONE: $phone");

                  if (phone.isNotEmpty) {
                    openWhatsApp(phone);
                  } else {
                    Get.snackbar("Error", "Support number not available");
                  }
                },
                child: const Text('Support'),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  final SubscriptionType s;
  final VoidCallback onTap;

  const _SubscriptionCard({required this.s, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left icon
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6A5AE0), Color(0xFF9D8CFF)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.workspace_premium, color: Colors.white),
            ),
            const SizedBox(width: 12),

            // Middle content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _Chip(text: '₹ ${s.amount}', color: Colors.green),
                      const SizedBox(width: 8),
                      _Chip(text: '${s.numberOfDays} days', color: Colors.blue),
                    ],
                  ),
                  if (s.description != null && s.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      s.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ],
              ),
            ),

            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;

  const _Chip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        text,
        style:
            TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
