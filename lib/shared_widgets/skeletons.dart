import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'cards.dart';

/// Lightweight, zero-dependency shimmer skeleton placeholder box.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 6,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.darkSurfaceSubtle : const Color(0xFFE5E7EB);
    final highlight = isDark
        ? const Color(0xFF2D3748)
        : const Color(0xFFF3F4F6);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value * 2 - 0.5;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(t - 1, 0),
              end: Alignment(t + 1, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton list matching [FlatSection] row density for loading states.
class LedgerSkeletonList extends StatelessWidget {
  const LedgerSkeletonList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return FlatSection(
      children: [
        for (var i = 0; i < itemCount; i++)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 150, height: 14),
                      SizedBox(height: 6),
                      SkeletonBox(width: 100, height: 11),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonBox(width: 72, height: 14),
                    SizedBox(height: 6),
                    SkeletonBox(width: 52, height: 18, borderRadius: 10),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Crisp, themed loading spinner.
class LoadingSpinner extends StatelessWidget {
  const LoadingSpinner({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.2,
        color: color ?? Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

/// Content-matched skeleton for [SummaryHeaderStrip].
class SummaryStripSkeleton extends StatelessWidget {
  const SummaryStripSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.9),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 86, height: 11),
                SizedBox(height: 6),
                SkeletonBox(width: 110, height: 17),
              ],
            ),
          ),
          Container(width: 1, height: 28, color: border),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 86, height: 11),
                SizedBox(height: 6),
                SkeletonBox(width: 110, height: 17),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Content-matched skeleton for Contacts, Transactions, Repayments, and Reports.
class IconListSkeleton extends StatelessWidget {
  const IconListSkeleton({
    super.key,
    this.itemCount = 6,
    this.leadingCircle = false,
  });

  final int itemCount;
  final bool leadingCircle;

  @override
  Widget build(BuildContext context) {
    return FlatSection(
      dividerIndent: 62,
      children: [
        for (var i = 0; i < itemCount; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                SkeletonBox(
                  width: 36,
                  height: 36,
                  borderRadius: leadingCircle ? 18 : 10,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 135, height: 13.5),
                      SizedBox(height: 5),
                      SkeletonBox(width: 95, height: 11),
                    ],
                  ),
                ),
                const SkeletonBox(width: 68, height: 14),
              ],
            ),
          ),
      ],
    );
  }
}

/// Content-matched skeleton for [DashboardScreen].
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: SkeletonBox(
            width: double.infinity,
            height: 152,
            borderRadius: 14,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              4,
              (_) => const Column(
                children: [
                  SkeletonBox(width: 44, height: 44, borderRadius: 12),
                  SizedBox(height: 6),
                  SkeletonBox(width: 36, height: 10),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SkeletonBox(width: 130, height: 14),
        ),
        const SizedBox(height: 10),
        FlatSection(
          children: [
            for (var i = 0; i < 3; i++)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 90, height: 11),
                          SizedBox(height: 6),
                          SkeletonBox(width: 115, height: 16),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 90, height: 11),
                          SizedBox(height: 6),
                          SkeletonBox(width: 115, height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
