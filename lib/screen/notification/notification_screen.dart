import 'package:flutter/material.dart';
import '../../data/model/notification/notification_model.dart';

class NotificationItem extends StatelessWidget {
  final NotificationModel model;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onMarkRead;

  const NotificationItem({super.key, required this.model, this.onTap, this.onDelete, this.onMarkRead});

  @override
  Widget build(BuildContext context) {
    final student = model.vendorId;


    return Card(
      color: const Color(0xFFFFF3E0),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                child: Icon(Icons.person),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(model.title ?? "Notification", style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(model.message ?? "", maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text(student.toString(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    const SizedBox(height: 4),
                    Text(model.createdAt ?? "", style: const TextStyle(fontSize: 11, color: Colors.black45)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Column(
              //   children: [
              //     IconButton(
              //       icon: Icon(Icons.mark_email_read, color: model.isRead == 1 ? Colors.green : Colors.grey),
              //       onPressed: onMarkRead,
              //     ),
              //     IconButton(
              //       icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              //       onPressed: onDelete,
              //     ),
              //   ],
              // )
            ],
          ),
        ),
      ),
    );
  }
}
