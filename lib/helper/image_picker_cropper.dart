import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:library_managment/utils/colors.dart';

final ImagePicker _picker = ImagePicker();

Future<File?> pickAndCropImage(
    BuildContext context, {
      double aspectRatio = 1, // default square
    }) async {
  try {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (pickedFile == null) return null;

    final Uint8List bytes = await pickedFile.readAsBytes();
    final CropController cropController = CropController();

    File? resultFile;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text("Crop Image"),
            backgroundColor: AppColors.primaryColor,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Crop(
                    controller: cropController,
                    image: bytes,
                    aspectRatio: aspectRatio,
                    onCropped: (croppedData) async {
                      final file = File("${pickedFile.path}_cropped.jpg");
                      await file.writeAsBytes(croppedData);
                      resultFile = file;
                      Navigator.pop(context);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        cropController.crop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text("Done"),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return resultFile;
  } catch (e) {
    debugPrint("pickAndCropImage error: $e");
    return null;
  }
}
