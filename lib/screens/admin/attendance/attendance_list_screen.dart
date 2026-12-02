import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../services/attendance_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/attendance_card.dart';
import '../../../widgets/state_views.dart';
import 'participant_attendance_detail_screen.dart';

/// Daftar peserta yang tercatat pada satu sesi.
class AttendanceListScreen extends StatefulWidget {
  const AttendanceListScreen({super.key, required this.session});

  final AttendanceSessionModel session;

  @override
  State<AttendanceListScreen> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreen> {
  bool _isLoading = true;
  String? _error;
  List<AttendanceRecordModel> _records = <AttendanceRecordModel>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final List<AttendanceRecordModel> records = await AttendanceService
          .instance
          .fetchForSession(widget.session.sessionId);
      if (!mounted) return;
      setState(() {
        _records = records;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = readableError(error);
        _isLoading = false;
      });
    }
  }

  int get _lateCount => _records
      .where(
        (AttendanceRecordModel record) =>
            record.checkInStatus == CheckInStatus.late,
      )
      .length;

  int get _pendingCount => _records
      .where((AttendanceRecordModel record) => !record.hasCheckedOut)
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Presensi Peserta')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat peserta...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.session.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateHelpers.formatSessionSchedule(widget.session.startAt, widget.session.endAt)}'
                    ' • ${widget.session.location}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.neutral,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      _Summary(label: 'Hadir', value: _records.length),
                      const SizedBox(width: 20),
                      _Summary(
                        label: 'Terlambat',
                        value: _lateCount,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 20),
                      _Summary(
                        label: 'Belum checkout',
                        value: _pendingCount,
                        color: AppColors.danger,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_records.isEmpty)
            const SizedBox(
              height: 260,
              child: EmptyView(
                title: 'Belum ada peserta',
                message: 'Peserta yang check-in akan muncul di sini.',
                icon: Icons.people_outline,
              ),
            )
          else
            for (final AttendanceRecordModel record in _records)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AttendanceCard(
                  record: record,
                  session: widget.session,
                  state: record.stateFor(widget.session, DateTime.now()),
                  onTap: () => _openDetail(record),
                ),
              ),
        ],
      ),
    );
  }

  void _openDetail(AttendanceRecordModel record) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ParticipantAttendanceDetailScreen(
          record: record,
          session: widget.session,
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.label,
    required this.value,
    this.color = AppColors.success,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          '$value',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.neutral),
        ),
      ],
    );
  }
}
