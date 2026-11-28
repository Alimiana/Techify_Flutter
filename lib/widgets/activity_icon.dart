import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ActivityIconStyle {
  final IconData icon;
  final Color bgColor;
  final Color fgColor;

  const ActivityIconStyle({
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });
}

class ActivityIcon extends StatelessWidget {
  final String type;
  final double size;
  final double iconSize;
  final double borderRadius;

  const ActivityIcon({
    super.key,
    required this.type,
    this.size = 36,
    this.iconSize = 18,
    this.borderRadius = 12,
  });

  static ActivityIconStyle getStyle(String type, {bool isDark = false}) {
    switch (type.toLowerCase()) {
      case 'pretest':
        return ActivityIconStyle(
          icon: Icons.assignment_turned_in_outlined,
          bgColor: isDark
              ? AppColors.primary.withValues(alpha: 0.18)
              : AppColors.tealBg,
          fgColor: isDark ? AppColors.darkPrimary : AppColors.tealFg,
        );
      case 'materi':
        return ActivityIconStyle(
          icon: Icons.menu_book_outlined,
          bgColor: isDark
              ? const Color(0xFF0EA5E9).withValues(alpha: 0.16)
              : AppColors.skyBg,
          fgColor: isDark ? const Color(0xFF7DD3FC) : AppColors.skyFg,
        );
      case 'video':
        return ActivityIconStyle(
          icon: Icons.play_circle_outline_rounded,
          bgColor: isDark
              ? const Color(0xFFF59E0B).withValues(alpha: 0.16)
              : AppColors.amberBg,
          fgColor: isDark ? const Color(0xFFFCD34D) : AppColors.amberFg,
        );
      case 'posttest':
        return ActivityIconStyle(
          icon: Icons.check_box_outlined,
          bgColor: isDark
              ? const Color(0xFF10B981).withValues(alpha: 0.16)
              : AppColors.emeraldBg,
          fgColor: isDark ? const Color(0xFF6EE7B7) : AppColors.emeraldFg,
        );
      case 'diskusi':
        return ActivityIconStyle(
          icon: Icons.chat_bubble_outline_rounded,
          bgColor: isDark
              ? AppColors.primary.withValues(alpha: 0.18)
              : AppColors.tealBg,
          fgColor: isDark ? AppColors.darkPrimary : AppColors.tealFg,
        );
      case 'jadwal':
      case 'presensi':
        return ActivityIconStyle(
          icon: Icons.calendar_today_outlined,
          bgColor: isDark
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.16)
              : AppColors.violetBg,
          fgColor: isDark ? const Color(0xFFC4B5FD) : AppColors.violetFg,
        );
      case 'manual':
        return ActivityIconStyle(
          icon: Icons.description_outlined,
          bgColor: isDark
              ? const Color(0xFFF43F5E).withValues(alpha: 0.16)
              : AppColors.roseBg,
          fgColor: isDark ? const Color(0xFFFDA4AF) : AppColors.roseFg,
        );
      case 'checkin':
        return ActivityIconStyle(
          icon: Icons.auto_awesome_outlined,
          bgColor: isDark
              ? const Color(0xFFF59E0B).withValues(alpha: 0.16)
              : AppColors.amberBg,
          fgColor: isDark ? const Color(0xFFFCD34D) : AppColors.amberFg,
        );
      case 'tugas':
        return ActivityIconStyle(
          icon: Icons.assignment_outlined,
          bgColor: isDark
              ? const Color(0xFF10B981).withValues(alpha: 0.16)
              : AppColors.emeraldBg,
          fgColor: isDark ? const Color(0xFF6EE7B7) : AppColors.emeraldFg,
        );
      default:
        return ActivityIconStyle(
          icon: Icons.menu_book_outlined,
          bgColor: isDark
              ? const Color(0xFF0EA5E9).withValues(alpha: 0.16)
              : AppColors.skyBg,
          fgColor: isDark ? const Color(0xFF7DD3FC) : AppColors.skyFg,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = getStyle(type, isDark: isDark);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(style.icon, size: iconSize, color: style.fgColor),
      ),
    );
  }
}
