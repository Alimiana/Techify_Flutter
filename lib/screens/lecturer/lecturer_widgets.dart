import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';

/// Palet warna yang mengikuti mode terang/gelap, selaras dengan tampilan mahasiswa.
class LPalette {
  final bool isDark;
  const LPalette(this.isDark);

  factory LPalette.of(BuildContext context) =>
      LPalette(Theme.of(context).brightness == Brightness.dark);

  Color get canvas => isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas;
  Color get surface => isDark ? AppColors.darkSurface : Colors.white;
  Color get surfaceMuted =>
      isDark ? AppColors.darkSurfaceElevated : AppColors.surfaceMuted;
  Color get border => isDark ? AppColors.darkBorder : AppColors.borderLight;
  Color get title => isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get sub =>
      isDark ? AppColors.darkTextSecondary : AppColors.textMuted;
  Color get accent => isDark ? AppColors.darkPrimary : AppColors.primary;
}

TextStyle lHeading(BuildContext context, {double size = 16, Color? color}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? LPalette.of(context).title,
    );

TextStyle lBody(BuildContext context, {double size = 13, Color? color, FontWeight? weight}) =>
    GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? LPalette.of(context).sub,
    );

class LCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const LCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class LSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const LSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    return Row(
      children: [
        Expanded(child: Text(title, style: lHeading(context, size: 15))),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: GoogleFonts.dmSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: p.accent,
              ),
            ),
          ),
      ],
    );
  }
}

class LPill extends StatelessWidget {
  final String text;
  final Color color;

  const LPill({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class LAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color color;

  const LAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.color = AppColors.primary,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _initials,
          style: GoogleFonts.plusJakartaSans(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

class LStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const LStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return LCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: lHeading(context, size: 20)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: lBody(context, size: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Header halaman dengan tombol kembali (untuk halaman detail).
class LBackHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  const LBackHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = LPalette.of(context);
    return Row(
      children: [
        Material(
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: p.border),
          ),
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(Icons.arrow_back_rounded, size: 18, color: p.title),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: lHeading(context, size: 17),
              ),
              if (subtitle != null)
                Text(subtitle!, style: lBody(context, size: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pembungkus halaman: scroll + lebar maksimum, sama seperti dashboard mahasiswa.
class LPage extends StatelessWidget {
  final Widget child;
  const LPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: child,
        ),
      ),
    );
  }
}

void showLSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0F172A),
        content: Text(
          message,
          style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
}