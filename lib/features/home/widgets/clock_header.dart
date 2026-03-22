// UI_SPEC.md — ClockHeader widget.
// Live clock (Timer.periodic 1s), greeting, progress, task count, duration estimate.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';
import '../../../providers/task_provider.dart';
import '../../../providers/settings_provider.dart';
import 'progress_ring.dart';

/// Header widget showing progress ring + live clock + greeting.
class ClockHeader extends ConsumerStatefulWidget {
  const ClockHeader({super.key});

  @override
  ConsumerState<ClockHeader> createState() => _ClockHeaderState();
}

class _ClockHeaderState extends ConsumerState<ClockHeader> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _greeting(String userName) {
    final hour = _now.hour;
    final name = userName.isNotEmpty ? ', $userName' : '';
    if (hour < 12) return 'Good morning$name';
    if (hour < 17) return 'Good afternoon$name';
    return 'Good evening$name';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;
    final settings = ref.watch(settingsProvider);
    final progressAsync = ref.watch(dailyProgressProvider);
    final countAsync = ref.watch(dailyProgressCountProvider);
    final durationAsync = ref.watch(durationEstimateProvider);
    final scoreAsync = ref.watch(dailyScoreProvider);

    final progress = progressAsync.asData?.value ?? 0.0;
    final count = countAsync.asData?.value ?? (completed: 0, total: 0);
    final durationMinutes = durationAsync.asData?.value ?? 0;
    final score = scoreAsync.asData?.value ?? 0;

    final timeStr = DateFormat('HH:mm').format(_now);
    final greeting = _greeting(settings.userName);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration:
          neuDecoration(tokens: tokens, style: NeuStyle.inset, radius: 30),
      child: Row(
        children: [
          // Progress ring
          Container(
            padding: const EdgeInsets.all(8),
            decoration: neuDecoration(
                tokens: tokens, style: NeuStyle.inset, radius: 40),
            child: ProgressRing(
              progress: progress,
              completedCount: count.completed,
              totalCount: count.total,
              accentColor: settings.accentColorValue,
              animate: settings.animationsEnabled &&
                  !MediaQuery.of(context).disableAnimations,
            ),
          ),
          const SizedBox(width: 16),
          // Right side: greeting + clock + counts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    color: tokens.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  timeStr,
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Syne',
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${count.completed}/${count.total} tasks'
                  '${score > 0 ? ' · $score pts' : ''}'
                  '${durationMinutes > 0 ? ' · ~${durationMinutes}min left' : ''}',
                  style: TextStyle(
                    color: tokens.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
