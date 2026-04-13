import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:library_managment/utils/colors.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String? notificationType = "All Students";
  String? deliveryMethod = "WhatsApp";
  File? selectedFile;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications",style: TextStyle(color: Colors.black),),
        backgroundColor: AppColors.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Expiring Today Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.red.shade50,
                border: Border(
                  left: BorderSide(color: Colors.redAccent, width: 4),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Expiring Today",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  SizedBox(height: 6),
                  Text("No seats expiring today."),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "Send Notification to Students",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Notification Type Dropdown
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Notification Type",
                border: OutlineInputBorder(),
              ),
              value: notificationType,
              items: ["All Students", "Expiring Students", "Custom Group"]
                  .map((type) => DropdownMenuItem(
                value: type,
                child: Text(type),
              ))
                  .toList(),
              onChanged: (val) {
                setState(() => notificationType = val);
              },
            ),
            const SizedBox(height: 16),

            // Title Field
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Message Field
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Message",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Upload Image Button
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Upload Image (Optional)"),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: () async {
                    FilePickerResult? result =
                    await FilePicker.platform.pickFiles(type: FileType.image);

                    if (result != null) {
                      setState(() {
                        selectedFile = File(result.files.single.path!);
                      });
                    }
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Choose File"),
                ),
                const SizedBox(height: 8),
                if (selectedFile != null)
                  Row(
                    children: [
                      const Icon(Icons.image, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedFile!.path.split('/').last,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Delivery Method Dropdown
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Delivery Method",
                border: OutlineInputBorder(),
              ),
              value: deliveryMethod,
              items: ["WhatsApp", "SMS", "Email"]
                  .map((method) => DropdownMenuItem(
                value: method,
                child: Text(method),
              ))
                  .toList(),
              onChanged: (val) {
                setState(() => deliveryMethod = val);
              },
            ),
            const SizedBox(height: 24),

            // Send Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  print("Send Notification clicked");
                },
                child: const Text(
                  "Send Notification",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
