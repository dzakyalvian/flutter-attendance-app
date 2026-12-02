import 'package:material_ui/material_ui.dart';

import '../models/attendance_session_model.dart';
import '../utils/app_theme.dart';
import '../utils/date_helpers.dart';

/// Kartu jadwal check-in dan check-out sebuah sesi.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({super.key, required this.session});

  final AttendanceSessionModel session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            _ScheduleRow(label: 'Check-in dibuka', time: session.checkInOpenAt),
            _ScheduleRow(label: 'Batas On Time', time: session.checkInDeadline),
            _ScheduleRow(label: 'Check-in ditutup', time: session.checkInCloseAt),
            const Divider(height: 20),
            _ScheduleRow(
              label: 'Check-out dibuka',
              time: session.checkOutOpenAt,
            ),
            _ScheduleRow(label: 'Target check-out', time: session.checkOutDueAt),
            _ScheduleRow(
              label: 'Check-out ditutup',
              time: session.checkOutCloseAt,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.label,
    required this.time,
    this.isLast = false,
  });

  final String label;
  final DateTime time;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.neutral),
            ),
          ),
          Text(
            '${DateHelpers.formatShortDate(time)} • '
            '${DateHelpers.formatTime(time)}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
