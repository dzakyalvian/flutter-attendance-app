import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/attendance_service.dart';
import '../../../services/session_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/date_helpers.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/confirmation_dialog.dart';
import '../../../widgets/schedule_card.dart';
import '../../../widgets/state_views.dart';
import '../../../widgets/status_badge.dart';
import '../attendance/attendance_list_screen.dart';
import 'session_form_screen.dart';

/// Detail sesi dari sudut pandang admin, termasuk aksi status sesi.
class AdminSessionDetailScreen extends StatefulWidget {
  const AdminSessionDetailScreen({
    super.key,
    required this.session,
    required this.user,
  });

  final AttendanceSessionModel session;
  final UserModel user;

  @override
  State<AdminSessionDetailScreen> createState() =>
      _AdminSessionDetailScreenState();
}

class _AdminSessionDetailScreenState extends State<AdminSessionDetailScreen> {
  late AttendanceSessionModel _session;
  List<AttendanceRecordModel> _records = <AttendanceRecordModel>[];

  bool _isLoading = true;
  bool _isUpdating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final AttendanceSessionModel? latest = await SessionService.instance
          .findById(_session.sessionId);
      final List<AttendanceRecordModel> records = await AttendanceService
          .instance
          .fetchForSession(_session.sessionId);

      if (!mounted) return;
      setState(() {
        _session = latest ?? _session;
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

  int get _presentCount => _records.length;

  int get _lateCount => _records
      .where(
        (AttendanceRecordModel record) =>
            record.checkInStatus == CheckInStatus.late,
      )
      .length;

  int get _pendingCount => _records
      .where((AttendanceRecordModel record) => !record.hasCheckedOut)
      .length;

  Future<void> _openEdit() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SessionFormScreen(
          user: widget.user,
          session: _session,
        ),
      ),
    );
    if (!mounted || saved != true) return;
    await _load();
  }

  Future<void> _updateStatus({
    required SessionStatus status,
    required String title,
    required String message,
    bool isDestructive = false,
  }) async {
    final bool confirmed = await showConfirmationDialog(
      context,
      title: title,
      message: message,
      confirmLabel: 'Ya',
      isDestructive: isDestructive,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isUpdating = true);
    try {
      final AttendanceSessionModel updated = await SessionService.instance
          .updateStatus(_session.sessionId, status);
      if (!mounted) return;
      setState(() {
        _session = updated;
        _isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status sesi berhasil diperbarui.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(readableError(error))),
      );
    }
  }

  void _openAttendanceList() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AttendanceListScreen(session: _session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Sesi'),
        actions: <Widget>[
          IconButton(
            onPressed: _isLoading ? null : _openEdit,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit sesi',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat sesi...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }

    final DateTime now = DateTime.now();

    return ListView(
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
                        _session.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge.session(_session.status),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _session.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.neutral,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                _InfoRow(
                  icon: Icons.event_outlined,
                  label: 'Waktu kegiatan',
                  value: DateHelpers.formatSessionSchedule(
                    _session.startAt,
                    _session.endAt,
                  ),
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Lokasi',
                  value: _session.location,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.info_outline,
                  label: 'Status',
                  value: _session.phaseLabel(now),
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
        ScheduleCard(session: _session),
        const SizedBox(height: 20),
        const Text(
          'Ringkasan Kehadiran',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SummaryItem(
                        label: 'Hadir',
                        value: _presentCount,
                        color: AppColors.success,
                      ),
                    ),
                    Expanded(
                      child: _SummaryItem(
                        label: 'Terlambat',
                        value: _lateCount,
                        color: AppColors.warning,
                      ),
                    ),
                    Expanded(
                      child: _SummaryItem(
                        label: 'Belum Checkout',
                        value: _pendingCount,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Pantau Presensi',
                  icon: Icons.fact_check_outlined,
                  variant: AppButtonVariant.outline,
                  onPressed: _openAttendanceList,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Kelola Status Sesi',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _buildStatusActions(),
      ],
    );
  }

  Widget _buildStatusActions() {
    switch (_session.status) {
      case SessionStatus.draft:
        return Column(
          children: <Widget>[
            AppButton(
              label: 'Publikasikan Sesi',
              icon: Icons.campaign_outlined,
              isLoading: _isUpdating,
              onPressed: () => _updateStatus(
                status: SessionStatus.published,
                title: 'Publikasikan Sesi',
                message:
                    'Sesi akan terlihat dan dapat diikuti oleh participant.',
              ),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Batalkan Sesi',
              variant: AppButtonVariant.danger,
              onPressed: _isUpdating
                  ? null
                  : () => _updateStatus(
                      status: SessionStatus.cancelled,
                      title: 'Batalkan Sesi',
                      message:
                          'Sesi yang dibatalkan tidak dapat diikuti oleh '
                          'participant.',
                      isDestructive: true,
                    ),
            ),
          ],
        );
      case SessionStatus.published:
        return Column(
          children: <Widget>[
            AppButton(
              label: 'Selesaikan Sesi',
              icon: Icons.task_alt,
              isLoading: _isUpdating,
              onPressed: () => _updateStatus(
                status: SessionStatus.completed,
                title: 'Selesaikan Sesi',
                message:
                    'Sesi akan ditandai selesai. Peserta yang belum check-out '
                    'akan berstatus Missing Checkout.',
              ),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Batalkan Sesi',
              variant: AppButtonVariant.danger,
              onPressed: _isUpdating
                  ? null
                  : () => _updateStatus(
                      status: SessionStatus.cancelled,
                      title: 'Batalkan Sesi',
                      message:
                          'Sesi yang dibatalkan tidak dapat diikuti oleh '
                          'participant.',
                      isDestructive: true,
                    ),
            ),
          ],
        );
      case SessionStatus.cancelled:
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Sesi ini telah dibatalkan.',
              style: TextStyle(fontSize: 13, color: AppColors.neutral),
            ),
          ),
        );
      case SessionStatus.completed:
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Sesi ini telah selesai.',
              style: TextStyle(fontSize: 13, color: AppColors.neutral),
            ),
          ),
        );
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          '$value',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11.5, color: AppColors.neutral),
        ),
      ],
    );
  }
}
