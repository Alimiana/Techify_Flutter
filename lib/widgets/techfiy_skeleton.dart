import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TechfiySkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const TechfiySkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 10,
  });

  @override
  State<TechfiySkeletonBox> createState() => _TechfiySkeletonBoxState();
}

class _TechfiySkeletonBoxState extends State<TechfiySkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? const Color(0xFF132A3A)
        : const Color(0xFFE0F2FE);
    final highlightColor = isDark
        ? AppColors.primary.withValues(alpha: 0.28)
        : const Color(0xFFCCFBF1);

    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) {
        final color = Color.lerp(
          baseColor,
          highlightColor,
          _animController.value,
        );
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// Skeleton universal untuk seluruh halaman daftar di Admin, Mahasiswa, maupun Dosen
/// (Pengguna, Whitelist NIM, Mata Kuliah, Pengumuman, Diskusi, Materi, Presensi).
class TechfiyListSkeleton extends StatelessWidget {
  final int itemCount;
  final bool showSearchBar;
  final bool showFilterChips;
  final bool showBanner;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const TechfiyListSkeleton({
    super.key,
    this.itemCount = 4,
    this.showSearchBar = false,
    this.showFilterChips = false,
    this.showBanner = false,
    this.maxWidth = 960,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 680;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);

    final effectivePadding =
        padding ??
        EdgeInsets.fromLTRB(isMobile ? 16 : 28, 16, isMobile ? 16 : 28, 36);

    return SingleChildScrollView(
      padding: effectivePadding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBanner) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TechfiySkeletonBox(width: 260, height: 13),
                      SizedBox(height: 6),
                      TechfiySkeletonBox(width: 190, height: 13),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (showSearchBar) ...[
                const TechfiySkeletonBox(height: 46, borderRadius: 14),
                const SizedBox(height: 10),
              ],
              if (showFilterChips) ...[
                const Row(
                  children: [
                    TechfiySkeletonBox(width: 72, height: 32, borderRadius: 999),
                    SizedBox(width: 8),
                    TechfiySkeletonBox(width: 88, height: 32, borderRadius: 999),
                    SizedBox(width: 8),
                    TechfiySkeletonBox(width: 70, height: 32, borderRadius: 999),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              ...List.generate(itemCount, (index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Row(
                    children: [
                      TechfiySkeletonBox(width: 44, height: 44, borderRadius: 12),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TechfiySkeletonBox(width: 210, height: 15),
                            SizedBox(height: 7),
                            TechfiySkeletonBox(width: 160, height: 12),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                      TechfiySkeletonBox(width: 68, height: 28, borderRadius: 8),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton beranda untuk Mahasiswa & Dosen (Kartu Hero + Grid Menu + Kartu Feed).
class TechfiyDashboardSkeleton extends StatelessWidget {
  const TechfiyDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 640;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TechfiySkeletonBox(width: 210, height: 24, borderRadius: 8),
        const SizedBox(height: 6),
        const TechfiySkeletonBox(width: 280, height: 14, borderRadius: 6),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TechfiySkeletonBox(width: 70, height: 13),
                      SizedBox(height: 8),
                      TechfiySkeletonBox(width: 130, height: 28),
                    ],
                  ),
                  TechfiySkeletonBox(width: 48, height: 48, borderRadius: 16),
                ],
              ),
              SizedBox(height: 16),
              TechfiySkeletonBox(height: 10, borderRadius: 999),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: isMobile ? 12 : 16,
            mainAxisSpacing: isMobile ? 12 : 16,
            mainAxisExtent: 120,
          ),
          itemBuilder: (_, _) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TechfiySkeletonBox(width: 40, height: 40, borderRadius: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TechfiySkeletonBox(width: 110, height: 14),
                      SizedBox(height: 5),
                      TechfiySkeletonBox(width: 85, height: 11),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class TechfiyCourseListSkeleton extends StatelessWidget {
  const TechfiyCourseListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TechfiySkeletonBox(width: 220, height: 24, borderRadius: 8),
        const SizedBox(height: 8),
        const TechfiySkeletonBox(width: 310, height: 14, borderRadius: 6),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TechfiySkeletonBox(width: 38, height: 38, borderRadius: 10),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TechfiySkeletonBox(width: 180, height: 15),
                        SizedBox(height: 6),
                        TechfiySkeletonBox(width: 140, height: 12),
                      ],
                    ),
                  ),
                  TechfiySkeletonBox(width: 48, height: 24, borderRadius: 8),
                ],
              ),
              SizedBox(height: 14),
              TechfiySkeletonBox(height: 8, borderRadius: 999),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(3, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TechfiySkeletonBox(width: 110, height: 13),
                    TechfiySkeletonBox(width: 85, height: 20, borderRadius: 6),
                  ],
                ),
                SizedBox(height: 10),
                TechfiySkeletonBox(width: 240, height: 18),
                SizedBox(height: 8),
                TechfiySkeletonBox(width: 290, height: 13),
                SizedBox(height: 16),
                TechfiySkeletonBox(height: 6, borderRadius: 999),
                SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TechfiySkeletonBox(height: 40, borderRadius: 10),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TechfiySkeletonBox(height: 40, borderRadius: 10),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class TechfiyAdminOverviewSkeleton extends StatelessWidget {
  const TechfiyAdminOverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TechfiySkeletonBox(width: 230, height: 22),
        const SizedBox(height: 8),
        const TechfiySkeletonBox(width: 290, height: 13),
        const SizedBox(height: 16),
        Row(
          children: List.generate(4, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < 3 ? 12 : 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TechfiySkeletonBox(width: 34, height: 34, borderRadius: 9),
                    SizedBox(height: 14),
                    TechfiySkeletonBox(width: 40, height: 24),
                    SizedBox(height: 6),
                    TechfiySkeletonBox(width: 75, height: 12),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: const Row(
            children: [
              TechfiySkeletonBox(width: 42, height: 42, borderRadius: 11),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TechfiySkeletonBox(width: 210, height: 15),
                    SizedBox(height: 6),
                    TechfiySkeletonBox(width: 260, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}