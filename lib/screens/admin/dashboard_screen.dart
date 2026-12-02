import 'package:material_ui/material_ui.dart';

import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../models/user_model.dart';
import '../../services/attendance_service.dart';
import '../../services/session_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helpers.dart';
import '../../utils/error_helper.dart';
import '../../widgets/app_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import 'attendance/attendance_list_screen.dart';
import 'attendance/monitoring_screen.dart';
import 'sessions/session_form_screen.dart';
import 'sessions/session_list_screen.dart';

/// Dashboard admin dengan ringkasan presensi (FR-11, FR-12).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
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

  List<AttendanceSessionModel> get _activeSessions {
    final DateTime now = DateTime.now();
    return _sessions
        .where(
          (AttendanceSessionModel session) =>
              session.isPublished && !session.hasEnded(now),
        )
        .toList();
  }

  Set<String> get _activeSessionIds =>
      _activeSessions.map((AttendanceSessionModel s) => s.sessionId).toSet();

  int get _presentCount => _records
      .where(
        (AttendanceRecordModel record) =>
            _activeSessionIds.contains(record.sessionId),
      )
      .length;

  int get _lateCount => _records
      .where(
        (AttendanceRecordModel record) =>
            _activeSessionIds.contains(record.sessionId) &&
            record.checkInStatus == CheckInStatus.late,
      )
      .length;

  int get _pendingCheckoutCount => _records
      .where(
        (AttendanceRecordModel record) =>
            _activeSessionIds.contains(record.sessionId) &&
            !record.hasCheckedOut,
      )
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat dashboard...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }

    final List<AttendanceSessionModel> active = _activeSessions;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: <Widget>[
          _AdminGreeting(user: widget.user),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: StatCard(
                  label: 'Sesi Aktif',
                  value: '${active.length}',
                  icon: Icons.event_available_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Hadir',
                  value: '$_presentCount',
                  icon: Icons.how_to_reg_outlined,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: StatCard(
                  label: 'Terlambat',
                  value: '$_lateCount',
                  icon: Icons.schedule,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Belum Checkout',
                  value: '$_pendingCheckoutCount',
                  icon: Icons.logout,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Sesi Aktif',
            actionLabel: 'Kelola',
            onAction: _openSessionList,
          ),
          if (active.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Tidak ada sesi aktif saat ini.',
                  style: TextStyle(fontSize: 13, color: AppColors.neutral),
                ),
              ),
            )
          else
            for (final AttendanceSessionModel session in active)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ActiveSessionTile(
                  session: session,
                  present: _countFor(session.sessionId),
                  late: _lateFor(session.sessionId),
                  pending: _pendingFor(session.sessionId),
                  onTap: () => _openAttendanceList(session),
                ),
              ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'Aksi Cepat'),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'Buat Sesi',
                  icon: Icons.add,
                  onPressed: _openCreateSession,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Monitoring',
                  icon: Icons.fact_check_outlined,
                  variant: AppButtonVariant.outline,
                  onPressed: _openMonitoring,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _countFor(String sessionId) => _records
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

  Future<void> _openCreateSession() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SessionFormScreen(user: widget.user),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  Future<void> _openSessionList() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SessionListScreen(user: widget.user),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  void _openMonitoring() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const AdminMonitoringScreen(),
      ),
    );
  }

  void _openAttendanceList(AttendanceSessionModel session) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AttendanceListScreen(session: session),
      ),
    );
  }
}

class _AdminGreeting extends StatelessWidget {
  const _AdminGreeting({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Dashboard Admin',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateHelpers.formatFullDate(DateTime.now()),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.neutral,
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Text(
            user.initials,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveSessionTile extends StatelessWidget {
  const _ActiveSessionTile({
    required this.session,
    required this.present,
    required this.late,
    required this.pending,
    required this.onTap,
  });

  final AttendanceSessionModel session;
  final int present;
  final int late;
  final int pending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                '${DateHelpers.formatTimeRange(session.startAt, session.endAt)}'
                ' • ${session.location}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.neutral,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  _MiniCount(label: 'Hadir', value: present, color: AppColors.success),
                  const SizedBox(width: 16),
                  _MiniCount(label: 'Late', value: late, color: AppColors.warning),
                  const SizedBox(width: 16),
                  _MiniCount(
                    label: 'Belum checkout',
                    value: pending,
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
  }
}

class _MiniCount extends StatelessWidget {
  const _MiniCount({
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
