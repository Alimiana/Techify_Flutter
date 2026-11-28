import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/curriculum_data.dart';
import '../../state/history_navigation_service.dart';
import '../../state/techfiy_controller.dart';
import '../../theme/app_theme.dart';

@JS('window.open')
external void _openBrowserTab(String url, String target);

class VideoLearningScreen extends StatefulWidget {
  final TechfiyController controller;
  final VoidCallback? onBack;

  /// Disiapkan untuk diisi oleh sisi Dosen saat menambahkan/mengubah link video per bab.
  /// Format key: 'KODE_MATKUL_bab_NOMOR' (contoh: 'PTI-201_bab_1').
  static final Map<String, String> customChapterUrls = <String, String>{};

  const VideoLearningScreen({super.key, required this.controller, this.onBack});

  @override
  State<VideoLearningScreen> createState() => _VideoLearningScreenState();
}

class _VideoLearningScreenState extends State<VideoLearningScreen> {
  CurriculumCourse? _selectedCourse;
  String _searchQuery = '';
  final Set<String> _watchedChapterKeys = <String>{};

  String _chapterKey(CurriculumCourse course, CurriculumChapter chapter) {
    return '${course.code.trim()}_bab_${chapter.number}';
  }

  String _normalizeUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  String _buildYoutubeUrl(CurriculumCourse course, CurriculumChapter chapter) {
    final key = _chapterKey(course, chapter);
    final lecturerUrl = VideoLearningScreen.customChapterUrls[key];
    if (lecturerUrl != null && lecturerUrl.trim().isNotEmpty) {
      return _normalizeUrl(lecturerUrl);
    }

    return HistoryNavigationService.buildDefaultYoutubeUrl(course, chapter);
  }

  void _openChapterYoutube(CurriculumCourse course, CurriculumChapter chapter) {
    final isEn = widget.controller.isEnglish;
    final key = _chapterKey(course, chapter);
    final youtubeUrl = _buildYoutubeUrl(course, chapter);
    final isFirstWatch = !_watchedChapterKeys.contains(key);

    final titleId =
        'Menonton video Bab ${chapter.number}: ${chapter.titleId} (${course.titleId})';
    final titleEn =
        'Watched Chapter ${chapter.number} video: ${chapter.titleEn} (${course.titleEn})';

    HistoryNavigationService.registerTarget(
      titleId: titleId,
      titleEn: titleEn,
      target: HistoryNavigationTarget(
        type: HistoryTargetType.videoYoutube,
        courseCode: course.code,
        chapterNumber: chapter.number,
        youtubeUrl: youtubeUrl,
      ),
    );

    _openBrowserTab(youtubeUrl, '_blank');

    setState(() {
      _watchedChapterKeys.add(key);
    });

    if (isFirstWatch) {
      widget.controller.addXp(20, titleId: titleId, titleEn: titleEn);
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0F172A),
        content: Text(
          isFirstWatch
              ? (isEn
                    ? 'Opening YouTube: ${chapter.titleEn} (+20 XP)'
                    : 'Membuka YouTube: ${chapter.titleId} (+20 XP)')
              : (isEn
                    ? 'Opening YouTube: ${chapter.titleEn}'
                    : 'Membuka YouTube: ${chapter.titleId}'),
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        action: SnackBarAction(
          label: isEn ? 'Copy Link' : 'Salin Link',
          textColor: const Color(0xFF5EEAD4),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: youtubeUrl));
          },
        ),
      ),
    );
  }

  int _watchedCountForCourse(CurriculumCourse course) {
    return course.chapters
        .where((ch) => _watchedChapterKeys.contains(_chapterKey(course, ch)))
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.controller.isEnglish;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 680;

    final surfaceColor = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : const Color(0xFF0F172A);
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : const Color(0xFF64748B);

    return Container(
      color: isDark ? AppColors.darkBgCanvas : AppColors.bgCanvas,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 28,
          isMobile ? 16 : 24,
          isMobile ? 16 : 28,
          36,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _selectedCourse == null ? 980 : 920,
            ),
            child: _selectedCourse == null
                ? _buildCourseOverview(
                    isEn: isEn,
                    isDark: isDark,
                    isMobile: isMobile,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    titleColor: titleColor,
                    subColor: subColor,
                  )
                : _buildCourseChaptersVideoView(
                    course: _selectedCourse!,
                    isEn: isEn,
                    isDark: isDark,
                    isMobile: isMobile,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    titleColor: titleColor,
                    subColor: subColor,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCourseOverview({
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final allCourses = CurriculumRepository.courses;
    final filteredCourses = _searchQuery.trim().isEmpty
        ? allCourses
        : allCourses.where((course) {
            final q = _searchQuery.toLowerCase();
            final inTitle =
                course.titleId.toLowerCase().contains(q) ||
                course.titleEn.toLowerCase().contains(q) ||
                course.code.toLowerCase().contains(q);
            final inChapters = course.chapters.any(
              (ch) =>
                  ch.titleId.toLowerCase().contains(q) ||
                  ch.titleEn.toLowerCase().contains(q),
            );
            return inTitle || inChapters;
          }).toList();

    Widget buildCourseCard(CurriculumCourse course, int index) {
      final totalVideos = course.chapters.length;
      final watchedVideos = _watchedCountForCourse(course);
      final ratio = totalVideos == 0 ? 0.0 : watchedVideos / totalVideos;

      return Material(
        color: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: index == 0 && !isDark
                ? const Color(0xFF99F6E4)
                : borderColor,
          ),
        ),
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedCourse = course;
            });
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: isDark
                        ? course.accentColor.withValues(alpha: 0.18)
                        : course.softBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      course.icon,
                      size: 22,
                      color: course.accentColor,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isEn ? course.titleEn : course.titleId,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.play_circle_outline_rounded,
                            size: 19,
                            color: Color(0xFFDC2626),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isEn
                            ? '$totalVideos chapter videos · $watchedVideos watched'
                            : '$totalVideos video bab · $watchedVideos ditonton',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: subColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 5,
                          backgroundColor: isDark
                              ? AppColors.darkSurfaceElevated
                              : const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rows = <Widget>[];
    if (isMobile) {
      for (int i = 0; i < filteredCourses.length; i++) {
        rows.add(buildCourseCard(filteredCourses[i], i));
        if (i != filteredCourses.length - 1) {
          rows.add(const SizedBox(height: 12));
        }
      }
    } else {
      for (int i = 0; i < filteredCourses.length; i += 2) {
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildCourseCard(filteredCourses[i], i)),
                const SizedBox(width: 16),
                Expanded(
                  child: i + 1 < filteredCourses.length
                      ? buildCourseCard(filteredCourses[i + 1], i + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
        if (i + 2 < filteredCourses.length) {
          rows.add(const SizedBox(height: 14));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (widget.onBack != null) ...[
              Material(
                color: surfaceColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: borderColor),
                ),
                child: InkWell(
                  onTap: widget.onBack,
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                        color: titleColor,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Video Learning' : 'Video Belajar',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 20 : 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? 'Select a course and click any chapter to watch its YouTube lesson'
                        : 'Pilih mata kuliah lalu klik bab untuk langsung menonton video YouTube',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          style: GoogleFonts.dmSans(fontSize: 13.5, color: titleColor),
          decoration: InputDecoration(
            hintText: isEn
                ? 'Search course or chapter topic...'
                : 'Cari mata kuliah atau judul bab...',
            hintStyle: GoogleFonts.dmSans(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        if (filteredCourses.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Center(
              child: Text(
                isEn
                    ? 'No matching courses or chapters found.'
                    : 'Mata kuliah atau bab tidak ditemukan.',
                style: GoogleFonts.dmSans(fontSize: 13.5, color: subColor),
              ),
            ),
          )
        else
          ...rows,
      ],
    );
  }

  Widget _buildCourseChaptersVideoView({
    required CurriculumCourse course,
    required bool isEn,
    required bool isDark,
    required bool isMobile,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleColor,
    required Color subColor,
  }) {
    final totalVideos = course.chapters.length;
    final watchedVideos = _watchedCountForCourse(course);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: borderColor),
              ),
              child: InkWell(
                onTap: () => setState(() => _selectedCourse = null),
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: titleColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${course.code} · ${course.lecturer}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn ? course.titleEn : course.titleId,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isMobile ? 19 : 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEn
                        ? '$totalVideos chapter videos · $watchedVideos watched · Click any chapter to open YouTube'
                        : '$totalVideos video bab · $watchedVideos ditonton · Klik bab untuk langsung membuka YouTube',
                    style: GoogleFonts.dmSans(fontSize: 12.5, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        ...course.chapters.map((chapter) {
          final isWatched = _watchedChapterKeys.contains(
            _chapterKey(course, chapter),
          );
          final estimatedMinutes = (chapter.readMinutes * 1.5).round();

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isWatched && !isDark
                      ? const Color(0xFF99F6E4)
                      : borderColor,
                ),
              ),
              child: InkWell(
                onTap: () => _openChapterYoutube(course, chapter),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 14 : 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: isMobile ? 84 : 112,
                        height: isMobile ? 58 : 68,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              course.accentColor.withValues(alpha: 0.88),
                              const Color(0xFF0F172A),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDC2626),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 7,
                              bottom: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  isEn
                                      ? 'Ch ${chapter.number}'
                                      : 'Bab ${chapter.number}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  isEn
                                      ? 'Chapter ${chapter.number} · ~$estimatedMinutes min video'
                                      : 'Bab ${chapter.number} · ~$estimatedMinutes mnt video',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                if (isWatched)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: const Color(0xFF6EE7B7),
                                      ),
                                    ),
                                    child: Text(
                                      isEn ? 'Watched' : 'Ditonton',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF047857),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isEn ? chapter.titleEn : chapter.titleId,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isEn ? chapter.summaryEn : chapter.summaryId,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                height: 1.4,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 10 : 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFFDC2626).withValues(alpha: 0.16)
                              : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFFDC2626)
                                      .withValues(alpha: 0.35)
                                : const Color(0xFFFECACA),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.smart_display_rounded,
                              size: 16,
                              color: Color(0xFFDC2626),
                            ),
                            if (!isMobile) ...[
                              const SizedBox(width: 6),
                              Text(
                                'YouTube',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFDC2626),
                                ),
                              ),
                            ],
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 13,
                              color: Color(0xFFDC2626),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
