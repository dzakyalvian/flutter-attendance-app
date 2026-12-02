import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_record_model.dart';
import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/attendance_service.dart';
import '../../../services/session_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/attendance_card.dart';
import '../../../widgets/state_views.dart';
import 'attendance_detail_screen.dart';

/// Riwayat presensi pribadi participant (FR-45 sampai FR-48).
class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  bool _isLoading = true;
  String? _error;
  AttendanceState? _filter;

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
      final List<AttendanceRecordModel> records = await AttendanceService
          .instance
          .fetchForParticipant(widget.user.uid);
      final List<AttendanceSessionModel> sessions =
          await SessionService.instance.fetchAll();

      if (!mounted) return;
      setState(() {
        _records = records;
        _sessionsById = <String, AttendanceSessionModel>{
          for (final AttendanceSessionModel session in sessions)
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

  List<_HistoryItem> _buildItems() {
    final DateTime now = DateTime.now();
    final List<_HistoryItem> items = <_HistoryItem>[];

    for (final AttendanceRecordModel record in _records) {
      final AttendanceSessionModel? session =
          _sessionsById[record.sessionId];
      if (session == null) continue;

      final AttendanceState state = record.stateFor(session, now);
      if (_filter != null && state != _filter) continue;

      items.add(_HistoryItem(record: record, session: session, state: state));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Presensi')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat riwayat...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }

    final List<_HistoryItem> items = _buildItems();

    return Column(
      children: <Widget>[
        SizedBox(
          height: 54,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: <Widget>[
              _FilterChip(
                label: 'Semua',
                selected: _filter == null,
                onSelected: () => setState(() => _filter = null),
              ),
              for (final AttendanceState state in AttendanceState.values)
                _FilterChip(
                  label: state.label,
                  selected: _filter == state,
                  onSelected: () => setState(() => _filter = state),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: items.isEmpty
                ? ListView(
                    children: <Widget>[
                      SizedBox(
                        height: 320,
                        child: EmptyView(
                          title: _records.isEmpty
                              ? 'Belum ada riwayat'
                              : 'Tidak ada data',
                          message: _records.isEmpty
                              ? 'Presensi yang Anda ikuti akan muncul di sini.'
                              : 'Tidak ada presensi dengan status ini.',
                          icon: Icons.history,
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final _HistoryItem item = items[index];
                      return AttendanceCard(
                        record: item.record,
                        session: item.session,
                        state: item.state,
                        onTap: () => _openDetail(item),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  void _openDetail(_HistoryItem item) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AttendanceDetailScreen(
          record: item.record,
          session: item.session,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.neutral,
        ),
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

class _HistoryItem {
  const _HistoryItem({
    required this.record,
    required this.session,
    required this.state,
  });

  final AttendanceRecordModel record;
  final AttendanceSessionModel session;
  final AttendanceState state;
}
