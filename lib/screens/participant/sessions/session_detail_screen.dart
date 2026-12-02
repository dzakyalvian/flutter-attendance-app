import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/attendance_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/schedule_card.dart';
import '../../../widgets/status_badge.dart';
import '../attendance/check_in_screen.dart';
import '../attendance/check_out_screen.dart';

/// Detail sesi untuk participant, termasuk tombol check-in/check-out.
class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({
    super.key,
    required this.session,
    required this.user,
  });

  final AttendanceSessionModel session;
  final UserModel user;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  AttendanceRecordModel? _record;

  @override
  void initState() {
    super.initState();
    _loadRecord();
  }

  void _loadRecord() {
    final AttendanceRecordModel? record = AttendanceService.instance
        .findRecord(widget.session.sessionId, widget.user.uid);
    setState(() => _record = record);
  }

  Future<void> _openCheckIn() async {
    final bool? success = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CheckInScreen(
          session: widget.session,
          user: widget.user,
        ),
      ),
    );
    if (!mounted || success != true) return;

    _loadRecord();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-in berhasil dicatat.')),
    );
  }

  Future<void> _openCheckOut() async {
    final bool? success = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CheckOutScreen(
          session: widget.session,
          user: widget.user,
        ),
      ),
    );
    if (!mounted || success != true) return;

    _loadRecord();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-out berhasil dicatat.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final AttendanceSessionModel session = widget.session;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Sesi')),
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
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.session(session.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    session.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.neutral,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.event_outlined,
                    label: 'Waktu kegiatan',
                    value: DateHelpers.formatSessionSchedule(
                      session.startAt,
                      session.endAt,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _DetailRow(
                    icon: Icons.place_outlined,
                    label: 'Lokasi',
                    value: session.location,
                  ),
                  const SizedBox(height: 8),
                  _DetailRow(
                    icon: Icons.info_outline,
                    label: 'Status',
                    value: session.phaseLabel(now),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Jadwal Presensi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ScheduleCard(session: session),
          const SizedBox(height: 20),
          const Text(
            'Status Kehadiran Anda',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _buildAttendanceStatus(now),
          const SizedBox(height: 24),
          _buildAction(now),
        ],
      ),
    );
  }

  Widget _buildAttendanceStatus(DateTime now) {
    final AttendanceRecordModel? record = _record;

    if (record == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Icon(Icons.info_outline, color: AppColors.neutral),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Anda belum melakukan check-in pada sesi ini.',
                  style: TextStyle(fontSize: 13, color: AppColors.neutral),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final AttendanceState state = record.stateFor(widget.session, now);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'Status akhir',
                    style: TextStyle(fontSize: 13, color: AppColors.neutral),
                  ),
                ),
                StatusBadge.attendance(state),
              ],
            ),
            const Divider(height: 22),
            _DetailRow(
              icon: Icons.login,
              label: 'Check-in',
              value:
                  '${DateHelpers.formatTime(record.checkInAt)} • '
                  '${record.checkInStatus.label}',
            ),
            const SizedBox(height: 8),
            _DetailRow(
              icon: Icons.logout,
              label: 'Check-out',
              value: record.checkOutAt == null
                  ? 'Belum check-out'
                  : DateHelpers.formatTime(record.checkOutAt!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(DateTime now) {
    final AttendanceSessionModel session = widget.session;
    final AttendanceRecordModel? record = _record;

    if (record == null) {
      if (!session.isPublished) {
        return const AppButton(label: 'Sesi tidak tersedia', onPressed: null);
      }
      if (now.isBefore(session.checkInOpenAt)) {
        return AppButton(
          label:
              'Check-in dibuka ${DateHelpers.formatTime(session.checkInOpenAt)}',
          onPressed: null,
        );
      }
      if (now.isAfter(session.checkInCloseAt)) {
        return const AppButton(label: 'Check-in ditutup', onPressed: null);
      }
      return AppButton(
        label: 'Check-in Sekarang',
        icon: Icons.login,
        onPressed: _openCheckIn,
      );
    }

    if (record.hasCheckedOut) {
      return const AppButton(
        label: 'Presensi Selesai',
        icon: Icons.task_alt,
        onPressed: null,
      );
    }

    if (!session.isPublished) {
      return const AppButton(label: 'Sesi tidak tersedia', onPressed: null);
    }
    if (now.isBefore(session.checkOutOpenAt)) {
      return AppButton(
        label:
            'Check-out dibuka ${DateHelpers.formatTime(session.checkOutOpenAt)}',
        onPressed: null,
      );
    }
    if (now.isAfter(session.checkOutCloseAt)) {
      return const AppButton(label: 'Check-out ditutup', onPressed: null);
    }

    return AppButton(
      label: 'Check-out Sekarang',
      icon: Icons.logout,
      onPressed: _openCheckOut,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.neutral),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(fontSize: 11.5, color: AppColors.neutral),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
