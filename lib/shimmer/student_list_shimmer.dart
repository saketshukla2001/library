import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class StudentListShimmer extends StatelessWidget {
  const StudentListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ===== Search Bar Shimmer =====
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 48,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // ===== List Shimmer =====
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: 8,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                child: Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Avatar shimmer
                          Container(
                            width: 50,
                            height: 50,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Text shimmer lines
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 14,
                                  width: 160,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 12,
                                  width: double.infinity,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 12,
                                  width: 180,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 12,
                                  width: 140,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Arrow shimmer
                          Container(
                            width: 16,
                            height: 16,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}