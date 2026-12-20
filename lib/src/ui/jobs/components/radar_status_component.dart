import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../controllers/radar_status_store.dart';
import 'radar_status_bar_widget.dart';

class RadarStatusComponent extends StatelessWidget {
  const RadarStatusComponent({
    super.key,
    required this.state,
    required this.onPause,
    required this.onResume,
    required this.onCheckNow,
  });

  final RadarStatusStoreState state;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCheckNow;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      RadarStatusStoreInitialState() ||
      RadarStatusStoreFailureState() => const SizedBox.shrink(),
      RadarStatusStoreSuccessState(:final status) => RadarStatusBarWidget(
        icon: status.isPaused ? Icons.pause_circle_outline : Icons.radar,
        text: _describeStatus(context, status),
        actions: [
          if (status.isOwner) ...[
            if (status.isPaused)
              TextButton(onPressed: onResume, child: Text(context.l10n.resume))
            else
              TextButton(onPressed: onPause, child: Text(context.l10n.pause)),
            TextButton(
              onPressed: status.hasPendingRequest ? null : onCheckNow,
              child: Text(context.l10n.check_now),
            ),
          ],
        ],
      ),
    };
  }

  String _describeStatus(BuildContext context, RadarStatus status) {
    final lastRun = status.lastRun?.finishedAt ?? status.lastRun?.startedAt;
    final lastCheck = lastRun == null
        ? context.l10n.not_yet
        : formatRadarTime(lastRun);

    if (status.hasPendingRequest) {
      return '${context.l10n.radar_check_requested} · $lastCheck';
    }

    if (status.isPaused) {
      return '${context.l10n.radar_paused} · $lastCheck';
    }

    final nextRunAt = status.nextRunAt;

    return context.l10n.last_check_x_next_y(
      lastCheck,
      nextRunAt == null ? '—' : formatRadarTime(nextRunAt),
    );
  }
}

String formatRadarTime(DateTime dateTime, {DateTime? now}) {
  final local = dateTime.toLocal();
  final today = (now ?? DateTime.now()).toLocal();

  String twoDigits(int number) => number.toString().padLeft(2, '0');
  final time = '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  final isSameDay =
      local.year == today.year &&
      local.month == today.month &&
      local.day == today.day;

  return isSameDay
      ? time
      : '${twoDigits(local.day)}/${twoDigits(local.month)} $time';
}
