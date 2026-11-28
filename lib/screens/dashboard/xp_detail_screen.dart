import 'package:flutter/material.dart';

import '../../state/techfiy_controller.dart';

class XpDetailScreen extends StatefulWidget {
  final TechfiyController controller;
  final int xp;
  final int level;
  final int xpToNextLevel;
  final double levelProgress;
  final VoidCallback onBack;

  const XpDetailScreen({
    super.key,
    required this.controller,
    required this.xp,
    required this.level,
    required this.xpToNextLevel,
    required this.levelProgress,
    required this.onBack,
  });

  @override
  State<XpDetailScreen> createState() => _XpDetailScreenState();
}

class _XpDetailScreenState extends State<XpDetailScreen> {
  bool _claimedTodayXp = false;

  static const Color _emeraldPrimary = Color(0xFF0E7A5F);
  static const Color _emeraldDark = Color(0xFF08634C);

  TechfiyController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A1F24) : Colors.white;
    final border = isDark ? Colors.white12 : const Color(0xFFE5E7EB);

    final dailyRewards = [10, 15, 20, 25, 30, 40, 50];
    final levelRules = [
      ('Level 1', '0 XP', false),
      ('Level 2 (Saat ini)', '200 XP', true),
      ('Level 3', '450 XP', false),
      ('Level 4', '750 XP', false),
      ('Level 5', '1.100 XP', false),
    ];
    final xpSources = [
      ('Pretest', '+40 XP'),
      ('Materi / Modul Ajar', '+25 XP / bab'),
      ('Unduh Materi', '+15 XP / modul'),
      ('Video Belajar (YouTube)', '+30 XP / video'),
      ('Pengumpulan Tugas', '+35 XP / tugas'),
      ('Posttest', '+60 XP'),
      ('Diskusi Kelas', '+15 XP topik • +10 XP balasan'),
      ('Jadwal Pelajaran & Manual Book', '+10 XP / hari'),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: widget.onBack,
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.t('Detail XP & Level', 'XP & Level Details'),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    c.t(
                      'Check-in harian, ketentuan level, dan perolehan poin belajar',
                      'Daily check-in, level rules, and learning point sources',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_emeraldPrimary, _emeraldDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    c.t('Level ${widget.level}', 'Level ${widget.level}'),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: Colors.white70,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.xp} XP',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: widget.levelProgress,
                  minHeight: 5,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    c.t(
                      '${widget.xpToNextLevel} XP lagi ke level ${widget.level + 1}',
                      '${widget.xpToNextLevel} XP more to level ${widget.level + 1}',
                    ),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5,
                    ),
                  ),
                  Text(
                    '${(widget.levelProgress * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.t('Check-in XP Harian', 'Daily XP Check-in'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        c.t(
                          'Klaim bonus XP beruntun setiap hari selama 7 hari',
                          'Claim consecutive bonus XP every day for 7 days',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Text(
                    _claimedTodayXp ? '1/7' : '0/7',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: List.generate(7, (idx) {
                  final isToday = idx == 0;
                  final isLocked = !isToday;
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: idx == 6 ? 0 : 6),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isToday
                            ? _emeraldPrimary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isToday ? _emeraldPrimary : border,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            c.t('Hari ${idx + 1}', 'Day ${idx + 1}'),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isToday ? _emeraldPrimary : null,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            isLocked
                                ? Icons.lock_outline
                                : Icons.monetization_on_outlined,
                            size: 16,
                            color: isLocked ? Colors.grey : Colors.amber[700],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '+${dailyRewards[idx]} XP',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isToday ? _emeraldPrimary : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _emeraldPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                ),
                onPressed: _claimedTodayXp
                    ? null
                    : () {
                        setState(() => _claimedTodayXp = true);
                        c.addXp(
                          10,
                          titleId: 'Check-in XP Harian - Hari 1',
                          titleEn: 'Daily XP Check-in - Day 1',
                        );
                      },
                icon: const Icon(Icons.card_giftcard, size: 16),
                label: Text(
                  _claimedTodayXp
                      ? c.t('XP Hari Ini Sudah Diklaim', 'Today XP Claimed')
                      : c.t(
                          'Klaim XP Hari Ini (+10 XP)',
                          'Claim Today XP (+10 XP)',
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isRow = constraints.maxWidth >= 640;
            final rulesCard = Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.t('Ketentuan Naik Level', 'Level Up Requirements'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...levelRules.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            r.$1,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: r.$3
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: r.$3 ? _emeraldPrimary : null,
                            ),
                          ),
                          Text(
                            r.$2,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: r.$3
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: r.$3 ? _emeraldPrimary : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );

            final sourcesCard = Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.t('Sumber Poin XP Belajar', 'Learning XP Sources'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...xpSources.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s.$1, style: const TextStyle(fontSize: 12.5)),
                          Text(
                            s.$2,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: _emeraldPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );

            if (!isRow) {
              return Column(
                children: [rulesCard, const SizedBox(height: 12), sourcesCard],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: rulesCard),
                const SizedBox(width: 14),
                Expanded(child: sourcesCard),
              ],
            );
          },
        ),
      ],
    );
  }
}
