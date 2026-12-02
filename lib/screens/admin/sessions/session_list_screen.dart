import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/session_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/session_card.dart';
import '../../../widgets/state_views.dart';
import 'admin_session_detail_screen.dart';
import 'session_form_screen.dart';

/// Daftar seluruh sesi presensi untuk admin (FR-15 sampai FR-21).
class SessionListScreen extends StatefulWidget {
  const SessionListScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  bool _isLoading = true;
  String? _error;
  SessionStatus? _filter;

  List<AttendanceSessionModel> _sessions = <AttendanceSessionModel>[];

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
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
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

  List<AttendanceSessionModel> get _visibleSessions {
    if (_filter == null) return _sessions;
    return _sessions
        .where((AttendanceSessionModel session) => session.status == _filter)
        .toList();
  }

  Future<void> _openForm({AttendanceSessionModel? session}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SessionFormScreen(
          user: widget.user,
          session: session,
        ),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  Future<void> _openDetail(AttendanceSessionModel session) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminSessionDetailScreen(
          session: session,
          user: widget.user,
        ),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Sesi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Buat Sesi'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat sesi...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }

    final List<AttendanceSessionModel> visible = _visibleSessions;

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
              for (final SessionStatus status in SessionStatus.values)
                _FilterChip(
                  label: status.label,
                  selected: _filter == status,
                  onSelected: () => setState(() => _filter = status),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: visible.isEmpty
                ? ListView(
                    children: <Widget>[
                      SizedBox(
                        height: 320,
                        child: EmptyView(
                          title: 'Belum ada sesi',
                          message: _sessions.isEmpty
                              ? 'Buat sesi presensi pertama Anda.'
                              : 'Tidak ada sesi dengan status ini.',
                          icon: Icons.event_note_outlined,
                          actionLabel: _sessions.isEmpty ? 'Buat Sesi' : null,
                          onAction: _sessions.isEmpty ? () => _openForm() : null,
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final AttendanceSessionModel session = visible[index];
                      return SessionCard(
                        session: session,
                        onTap: () => _openDetail(session),
                        trailing: IconButton(
                          onPressed: () => _openForm(session: session),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Edit sesi',
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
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
