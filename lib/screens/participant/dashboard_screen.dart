import 'package:material_ui/material_ui.dart';

import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../models/user_model.dart';
import '../../services/attendance_service.dart';
import '../../services/session_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helpers.dart';
import '../../utils/error_helper.dart';
import '../../widgets/attendance_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/session_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import 'history/attendance_detail_screen.dart';
import 'sessions/available_sessions_screen.dart';
import 'sessions/session_detail_screen.dart';

/// Dashboard utama participant.
class ParticipantDashboardScreen extends StatefulWidget {
  const ParticipantDashboardScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<ParticipantDashboardScreen> createState() =>
      _ParticipantDashboardScreenState();
}

class _ParticipantDashboardScreenState
    extends State<ParticipantDashboardScreen> {
  bool _isLoading = true;
  String? _error;

  List<AttendanceSessionModel> _todaySessions = <AttendanceSessionModel>[];
  List<AttendanceRecordModel> _records = <AttendanceRecordModel>[];
  Map<String, AttendanceSessionModel> _sessionsById =
      <String, AttendanceSessionModel>{};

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
      final List<AttendanceSessionModel> published =
          await SessionService.instance.fetchPublished();
      final List<AttendanceRecordModel> records = await AttendanceService
          .instance
          .fetchForParticipant(widget.user.uid);
      final List<AttendanceSessionModel> all =
          await SessionService.instance.fetchAll();

      final DateTime now = DateTime.now();
      final List<AttendanceSessionModel> today = published
          .where(
            (AttendanceSessionModel session) =>
                DateHelpers.isSameDay(session.startAt, now) ||
                session.isCheckInOpen(now),
          )
          .toList();

      if (!mounted) return;
      setState(() {
        _todaySessions = today;
        _records = records;
        _sessionsById = <String, AttendanceSessionModel>{
          for (final AttendanceSessionModel session in all)
            session.sessionId: session,
        };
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

  int get _completedCount => _records
      .where((AttendanceRecordModel record) => record.hasCheckedOut)
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat dashboard...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: <Widget>[
          _GreetingHeader(user: widget.user),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: StatCard(
                  label: 'Hadir',
                  value: '${_records.length}',
                  icon: Icons.how_to_reg_outlined,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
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
                  label: 'Selesai',
                  value: '$_completedCount',
                  icon: Icons.task_alt,
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Sesi Hari Ini',
            actionLabel: 'Lihat semua',
            onAction: _openAllSessions,
          ),
          if (_todaySessions.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Tidak ada sesi presensi hari ini.',
                  style: TextStyle(fontSize: 13, color: AppColors.neutral),
                ),
              ),
            )
          else
            for (final AttendanceSessionModel session in _todaySessions)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SessionCard(
                  session: session,
                  onTap: () => _openSessionDetail(session),
                ),
              ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'Aktivitas Terakhir'),
          _buildLatestActivity(),
        ],
      ),
    );
  }

  Widget _buildLatestActivity() {
    if (_records.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Belum ada riwayat presensi.',
            style: TextStyle(fontSize: 13, color: AppColors.neutral),
          ),
        ),
      );
    }

    final AttendanceRecordModel latest = _records.first;
    final AttendanceSessionModel? session = _sessionsById[latest.sessionId];
    if (session == null) {
      return const SizedBox.shrink();
    }

    return AttendanceCard(
      record: latest,
      session: session,
      state: latest.stateFor(session, DateTime.now()),
      onTap: () => _openAttendanceDetail(latest, session),
    );
  }

  Future<void> _openSessionDetail(AttendanceSessionModel session) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SessionDetailScreen(
          session: session,
          user: widget.user,
        ),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  void _openAllSessions() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AvailableSessionsScreen(user: widget.user),
      ),
    );
  }

  void _openAttendanceDetail(
    AttendanceRecordModel record,
    AttendanceSessionModel session,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            AttendanceDetailScreen(record: record, session: session),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final String firstName = user.displayName.trim().split(' ').first;

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Halo, $firstName',
                style: const TextStyle(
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
