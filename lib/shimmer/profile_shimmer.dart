import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SidebarShimmer extends StatelessWidget {
  const SidebarShimmer({super.key});

  Widget box({double height = 12, double width = double.infinity}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget menuItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          box(height: 24, width: 24),
          const SizedBox(width: 12),
          box(height: 14, width: 120),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        children: [
          const SizedBox(height: 10),

          // profile image
          Container(
            height: 90,
            width: 90,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(height: 12),

          box(height: 16, width: 150),
          const SizedBox(height: 8),
          box(height: 12, width: 200),

          const SizedBox(height: 20),

          // library card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box(height: 14, width: 120),
                  const SizedBox(height: 10),
                  box(height: 12, width: 180),
                  const SizedBox(height: 8),
                  box(height: 12, width: 120),
                  const SizedBox(height: 8),
                  box(height: 12, width: 160),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // menu shimmer
          menuItem(),
          menuItem(),
          menuItem(),
          menuItem(),
          menuItem(),
          menuItem(),
        ],
      ),
    );
  }
}