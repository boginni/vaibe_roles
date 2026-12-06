import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../app/extensions/context_extensions.dart';
import '../controllers/radar_status_store.dart';

class RadarStatusComponent extends StatelessWidget {
  const RadarStatusComponent({
    super.key,
    required this.state,
    required this.onSignIn,
    required this.onPause,
    required this.onResume,
    required this.onCheckNow,
  });

  final RadarStatusStoreState state;
  final VoidCallback onSignIn;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCheckNow;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      RadarStatusStoreInitialState() ||
      RadarStatusStoreHiddenState() ||
      RadarStatusStoreFailureState() => const SizedBox.shrink(),
      RadarStatusStoreSignedOutState() => _bar(
        context,
        icon: Icons.cloud_off_outlined,
        text: context.l10n.sign_in_to_see_the_shared_radar,
        muted: true,
        actions: [
          TextButton(onPressed: onSignIn, child: Text(context.l10n.sign_in)),
        ],
      ),
      RadarStatusStoreSuccessState(:final status) => _bar(
        context,
        icon: status.isPaused ? Icons.pause_circle_outline : Icons.radar,
        text: _describe(context, status),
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

  String _describe(BuildContext context, RadarStatus status) {
    final lastRun = status.lastRun?.finishedAt ?? status.lastRun?.startedAt;
    final last = lastRun == null
        ? context.l10n.not_yet
        : formatRadarTime(lastRun);

    if (status.hasPendingRequest) {
      return '${context.l10n.radar_check_requested} · $last';
    }

    if (status.isPaused) {
      return '${context.l10n.radar_paused} · $last';
    }

    final next = status.nextRunAt;

    return context.l10n.last_check_x_next_y(
      last,
      next == null ? '—' : formatRadarTime(next),
    );
  }

  Widget _bar(
    BuildContext context, {
    required IconData icon,
    required String text,
    bool muted = false,
    List<Widget> actions = const [],
  }) {
    final color = muted
        ? context.colorScheme.onSurfaceVariant
        : context.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

String formatRadarTime(DateTime value, {DateTime? now}) {
  final local = value.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  final time = '${two(local.hour)}:${two(local.minute)}';
  final sameDay =
      local.year == today.year &&
      local.month == today.month &&
      local.day == today.day;

  return sameDay ? time : '${two(local.day)}/${two(local.month)} $time';
}
