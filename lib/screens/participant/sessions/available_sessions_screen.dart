import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/session_service.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/session_card.dart';
import '../../../widgets/state_views.dart';
import 'session_detail_screen.dart';

/// Daftar sesi presensi yang sudah dipublikasikan (FR-24, FR-26).
class AvailableSessionsScreen extends StatefulWidget {
  const AvailableSessionsScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<AvailableSessionsScreen> createState() =>
      _AvailableSessionsScreenState();
}

class _AvailableSessionsScreenState extends State<AvailableSessionsScreen> {
  bool _isLoading = true;
  String? _error;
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
          await SessionService.instance.fetchPublished();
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

  Future<void> _openDetail(AttendanceSessionModel session) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sesi Tersedia')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView(message: 'Memuat sesi...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _load);
    }
    if (_sessions.isEmpty) {
      return const EmptyView(
        title: 'Belum ada sesi',
        message: 'Sesi presensi yang dipublikasikan akan muncul di sini.',
        icon: Icons.event_busy_outlined,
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
          return SessionCard(
            session: session,
            onTap: () => _openDetail(session),
          );
        },
      ),
    );
  }
}
