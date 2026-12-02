import 'package:material_ui/material_ui.dart';

import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../utils/app_theme.dart';
import '../utils/date_helpers.dart';
import 'status_badge.dart';

/// Kartu ringkasan satu record presensi.
class AttendanceCard extends StatelessWidget {
  const AttendanceCard({
    super.key,
    required this.record,
    required this.session,
    required this.state,
    this.onTap,
  });

  final AttendanceRecordModel record;
  final AttendanceSessionModel session;
  final AttendanceState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  _initial(record.participantName),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateHelpers.formatShortDate(record.checkInAt)} • '
                      'Check-in ${DateHelpers.formatTime(record.checkInAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.neutral,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.attendance(state),
            ],
          ),
        ),
      ),
    );
  }

  static String _initial(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }
}
