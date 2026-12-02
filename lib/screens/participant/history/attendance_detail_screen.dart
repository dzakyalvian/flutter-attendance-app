import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/photo_box.dart';
import '../../../widgets/status_badge.dart';

/// Detail satu record presensi participant.
class AttendanceDetailScreen extends StatelessWidget {
  const AttendanceDetailScreen({
    super.key,
    required this.record,
    required this.session,
  });

  final AttendanceRecordModel record;
  final AttendanceSessionModel session;

  @override
  Widget build(BuildContext context) {
    final AttendanceState state = record.stateFor(session, DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Presensi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          session.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.attendance(state),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.event_outlined,
                    text: DateHelpers.formatSessionSchedule(
                      session.startAt,
                      session.endAt,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.place_outlined,
                    text: session.location,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Waktu Presensi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: <Widget>[
                  _TimeRow(
                    label: 'Check-in',
                    value: DateHelpers.formatDateTime(record.checkInAt),
                  ),
                  const Divider(height: 22),
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Status check-in',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.neutral,
                          ),
                        ),
                      ),
                      StatusBadge.checkIn(record.checkInStatus),
                    ],
                  ),
                  const Divider(height: 22),
                  _TimeRow(
                    label: 'Check-out',
                    value: record.checkOutAt == null
                        ? 'Belum check-out'
                        : DateHelpers.formatDateTime(record.checkOutAt!),
                  ),
                  const Divider(height: 22),
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Status akhir',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.neutral,
                          ),
                        ),
                      ),
                      StatusBadge.attendance(state),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Foto Bukti',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          PhotoBox(
            label: 'Foto check-in',
            path: record.checkInPhotoPath,
          ),
          const SizedBox(height: 12),
          PhotoBox(
            label: record.checkOutPhotoPath == null
                ? 'Belum ada foto check-out'
                : 'Foto check-out',
            path: record.checkOutPhotoPath,
            icon: Icons.logout,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.neutral),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, color: AppColors.neutral),
          ),
        ),
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.neutral),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
