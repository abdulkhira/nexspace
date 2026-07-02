import 'package:flutter/material.dart';

/// Animated shimmer skeleton used wherever loading > ~1s
class SkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      ),
    );
  }
}

// ── Pre-built skeleton layouts ─────────────────────────────────────────────

/// Home feed swipe card skeleton
class HomeCardSkeleton extends StatelessWidget {
  const HomeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          // Card
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SkeletonBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.58,
              borderRadius: 24,
            ),
          ),
          const SizedBox(height: 20),
          // Action buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SkeletonBox(width: 56, height: 56, borderRadius: 28),
              SkeletonBox(width: 64, height: 64, borderRadius: 32),
              SkeletonBox(width: 56, height: 56, borderRadius: 28),
            ],
          ),
        ],
      ),
    );
  }
}

/// NexSpaces grid skeleton
class BrowseGridSkeleton extends StatelessWidget {
  const BrowseGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (_, __) => SkeletonBox(
        width: double.infinity,
        height: double.infinity,
        borderRadius: 20,
      ),
    );
  }
}

/// Map popup profile skeleton (shown in info window)
class MapProfileSkeleton extends StatelessWidget {
  const MapProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      width: 220,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 3))
        ],
      ),
      child: Row(
        children: [
          SkeletonBox(width: 48, height: 48, borderRadius: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SkeletonBox(width: 100, height: 14),
                const SizedBox(height: 6),
                SkeletonBox(width: 70, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chat list skeleton
class ChatListSkeleton extends StatelessWidget {
  const ChatListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 6,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Row(
        children: [
          SkeletonBox(width: 52, height: 52, borderRadius: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 120, height: 14),
                const SizedBox(height: 8),
                SkeletonBox(width: 200, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SkeletonBox(width: 40, height: 10),
        ],
      ),
    );
  }
}

/// Notification list skeleton
class NotificationSkeleton extends StatelessWidget {
  const NotificationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 5,
      padding: const EdgeInsets.all(20),
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) => SkeletonBox(
          width: double.infinity, height: 72, borderRadius: 14),
    );
  }
}

class PremiumPlanSkeleton extends StatelessWidget {
  const PremiumPlanSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: List.generate(3, (index) => Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: SkeletonBox(
              width: double.infinity,
              height: 120,
              borderRadius: 20,
            ),
          )),
        ),
      ),
    );
  }
}
