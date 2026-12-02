import 'package:material_ui/material_ui.dart';

import '../models/attendance_session_model.dart';
import '../utils/app_theme.dart';
import '../utils/date_helpers.dart';
import 'status_badge.dart';

/// Kartu ringkasan sesi presensi.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.onTap,
    this.trailing,
    this.showStatus = true,
  });

  final AttendanceSessionModel session;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      session.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (showStatus) ...<Widget>[
                    const SizedBox(width: 8),
                    StatusBadge.session(session.status),
                  ],
                  ?trailing,
                ],
              ),
              const SizedBox(height: 10),
              _InfoLine(
                icon: Icons.event_outlined,
                text:
                    '${DateHelpers.dayLabel(session.startAt)} • '
                    '${DateHelpers.formatTimeRange(session.startAt, session.endAt)}',
              ),
              const SizedBox(height: 6),
              _InfoLine(icon: Icons.place_outlined, text: session.location),
              const SizedBox(height: 6),
              _InfoLine(
                icon: Icons.info_outline,
                text: session.phaseLabel(now),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = color ?? AppColors.neutral;
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: effectiveColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12.5, color: effectiveColor),
          ),
        ),
      ],
    );
  }
}
