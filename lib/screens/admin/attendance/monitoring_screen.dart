import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../services/attendance_service.dart';
import '../../../services/session_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/state_views.dart';
import '../../../widgets/status_badge.dart';
import 'attendance_list_screen.dart';

/// Monitoring seluruh sesi presensi (FR-49 sampai FR-53).
class AdminMonitoringScreen extends StatefulWidget {
  const AdminMonitoringScreen({super.key});

  @override
  State<AdminMonitoringScreen> createState() => _AdminMonitoringScreenState();
}

class _AdminMonitoringScreenState extends State<AdminMonitoringScreen> {
  bool _isLoading = true;
  String? _error;

  List<AttendanceSessionModel> _sessions = <AttendanceSessionModel>[];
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
      final List<AttendanceSessionModel> sessions =
          await SessionService.instance.fetchAll();
      final List<AttendanceRecordModel> records =
          await AttendanceService.instance.fetchAll();

      if (!mounted) return;
      setState(() {
        _sessions = sessions;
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

  int _presentFor(String sessionId) => _records
      .where((AttendanceRecordModel record) => record.sessionId == sessionId)
      .length;

  int _lateFor(String sessionId) => _records
      .where(
        (AttendanceRecordModel record) =>
            record.sessionId == sessionId &&
            record.checkInStatus == CheckInStatus.late,
      )
      .length;

  int _pendingFor(String sessionId) => _records
      .where(
        (AttendanceRecordModel record) =>
            record.sessionId == sessionId && !record.hasCheckedOut,
      )
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoring Presensi')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat monitoring...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }
    if (_sessions.isEmpty) {
      return const EmptyView(
        title: 'Belum ada sesi',
        message: 'Sesi presensi akan muncul di sini setelah dibuat.',
        icon: Icons.fact_check_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _sessions.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final AttendanceSessionModel session = _sessions[index];
          final int present = _presentFor(session.sessionId);

          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openAttendance(session),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            session.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge.session(session.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${DateHelpers.formatShortDate(session.startAt)} • '
                      '${session.location}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.neutral,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (present == 0)
                      const Text(
                        'Belum ada peserta yang check-in.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.neutral,
                        ),
                      )
                    else
                      Row(
                        children: <Widget>[
                          _CountBadge(
                            label: 'Hadir',
                            value: present,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 14),
                          _CountBadge(
                            label: 'Late',
                            value: _lateFor(session.sessionId),
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 14),
                          _CountBadge(
                            label: 'Belum checkout',
                            value: _pendingFor(session.sessionId),
                            color: AppColors.danger,
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.neutral,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAttendance(AttendanceSessionModel session) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AttendanceListScreen(session: session),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({
    required this.label,
    required this.value,
    required this.color,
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
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.neutral),
        ),
      ],
    );
  }
}
