// lib/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/shimmer/notification_shimmer.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/notification/notification_controller.dart';
import '../../data/model/notification/notification_model.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({super.key});

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  final NotificationController ctrl = Get.find<NotificationController>();

  @override
  void initState() {
    super.initState();
    ctrl.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: AppColors.primaryColor,
        elevation: 1,
      ),
      body: Obx(() {
        /// Loading
        if (ctrl.isLoading.value) {
          return const Center(child: NotificationShimmer());
        }

        /// Error
        if (ctrl.errorMessage.isNotEmpty) {
          return Center(
            child: Text(
              ctrl.errorMessage.value,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        /// Empty State
        if (ctrl.notifications.isEmpty) {
          return const Center(
            child: Text("No notifications found"),
          );
        }

        /// List
        return RefreshIndicator(
          onRefresh: ctrl.refresh, // pull to refresh also works
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: ctrl.notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final NotificationModel m = ctrl.notifications[index];

              return NotificationItem(
                model: m,
                onDelete: () async {
                  await ctrl.deleteNotification(m);
                  await ctrl.fetchNotifications();
                },
              );
            },
          ),
        );
      }),
    );
  }
}

class NotificationItem extends StatelessWidget {
  final NotificationModel model;
  final VoidCallback? onDelete;

  const NotificationItem({
    super.key,
    required this.model,
    this.onDelete,
  });

  String formatDate(String? date) {
    if (date == null || date.isEmpty) return '';

    try {
      final DateTime parsed = DateTime.parse(date).toLocal();
      return "${parsed.day.toString().padLeft(2, '0')} "
          "${_month(parsed.month)} "
          "${parsed.year}, "
          "${_formatHour(parsed.hour)}:"
          "${parsed.minute.toString().padLeft(2, '0')} "
          "${parsed.hour >= 12 ? 'PM' : 'AM'}";
    } catch (e) {
      return date; // fallback
    }
  }

  String _month(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[m - 1];
  }

  String _formatHour(int h) {
    final hour = h % 12;
    return (hour == 0 ? 12 : hour).toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primaryColor,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.notifications)),
        title: Text(model.title ?? "Notification"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(model.message ?? ""),
            const SizedBox(height: 4),
            Text(
              formatDate(model.createdAt),
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}