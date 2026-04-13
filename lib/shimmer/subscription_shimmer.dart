import 'package:flutter/material.dart';
import 'package:library_managment/utils/colors.dart';

class SubscriptionShimmer extends StatefulWidget {
  const SubscriptionShimmer({super.key});

  @override
  State<SubscriptionShimmer> createState() => _SubscriptionShimmerState();
}

class _SubscriptionShimmerState extends State<SubscriptionShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: 6,
      itemBuilder: (context, index) {
        return _ShimmerCard(controller: _controller);
      },
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final AnimationController controller;
  const _ShimmerCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final double pos = controller.value * 2 - 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _shimmerBox(48, 48, pos, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(14, double.infinity, pos),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _shimmerBox(12, 70, pos, radius: 20),
                        const SizedBox(width: 8),
                        _shimmerBox(12, 80, pos, radius: 20),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _shimmerBox(12, double.infinity, pos),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _shimmerBox(double height, double width, double pos, {double radius = 6}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + pos, -0.3),
            end: Alignment(1 + pos, 0.3),
            colors: const [
              Color(0xFFE0E0E0),
              Color(0xFFF5F5F5),
              Color(0xFFE0E0E0),
            ],
          ),
        ),
      ),
    );
  }
}