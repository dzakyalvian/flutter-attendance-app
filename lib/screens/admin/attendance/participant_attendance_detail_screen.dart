import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/photo_box.dart';
import '../../../widgets/status_badge.dart';

/// Detail presensi seorang participant untuk admin.
class ParticipantAttendanceDetailScreen extends StatelessWidget {
  const ParticipantAttendanceDetailScreen({
    super.key,
    required this.record,
    required this.session,
  });

  final AttendanceRecordModel record;
  final AttendanceSessionModel session;

  @override
  Widget build(BuildContext context) {
    final AttendanceState state = record.stateFor(session, DateTime.now());
    final String initial = record.participantName.trim().isEmpty
        ? '?'
        : record.participantName.trim().substring(0, 1).toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Peserta')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          record.participantName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'UID: ${record.participantUid}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.neutral,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StatusBadge.attendance(state),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Sesi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    session.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateHelpers.formatSessionSchedule(
                      session.startAt,
                      session.endAt,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.neutral,
                    ),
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
