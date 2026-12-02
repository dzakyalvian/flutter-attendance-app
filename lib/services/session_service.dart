import '../models/attendance_session_model.dart';
import 'dummy_data.dart';

/// Service sesi presensi (sementara memakai data dummy).
///
/// Semua method mengembalikan Future agar pada Phase 4A cukup diganti
/// dengan query Firestore tanpa mengubah layar.
class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();

  static const Duration _delay = Duration(milliseconds: 350);

  final List<AttendanceSessionModel> _sessions =
      List<AttendanceSessionModel>.of(DummyData.sessions);

  int _idCounter = 100;

  Future<List<AttendanceSessionModel>> fetchAll() async {
    await Future<void>.delayed(_delay);
    final List<AttendanceSessionModel> result =
        List<AttendanceSessionModel>.of(_sessions);
    result.sort(
      (AttendanceSessionModel a, AttendanceSessionModel b) =>
          b.startAt.compareTo(a.startAt),
    );
    return result;
  }

  /// Sesi yang boleh dilihat participant: hanya yang Published.
  Future<List<AttendanceSessionModel>> fetchPublished() async {
    final List<AttendanceSessionModel> all = await fetchAll();
    return all
        .where((AttendanceSessionModel session) => session.isPublished)
        .toList();
  }

  Future<AttendanceSessionModel?> findById(String sessionId) async {
    await Future<void>.delayed(_delay);
    for (final AttendanceSessionModel session in _sessions) {
      if (session.sessionId == sessionId) return session;
    }
    return null;
  }

  /// Menyimpan sesi baru atau memperbarui sesi yang sudah ada.
  Future<AttendanceSessionModel> save(AttendanceSessionModel session) async {
    await Future<void>.delayed(_delay);

    final int index = _sessions.indexWhere(
      (AttendanceSessionModel item) => item.sessionId == session.sessionId,
    );

    final AttendanceSessionModel saved = session.copyWith(
      sessionId: session.sessionId.isEmpty ? _nextId() : session.sessionId,
      updatedAt: DateTime.now(),
    );

    if (index == -1) {
      _sessions.add(saved);
    } else {
      _sessions[index] = saved;
    }
    return saved;
  }

  Future<AttendanceSessionModel> updateStatus(
    String sessionId,
    SessionStatus status,
  ) async {
    await Future<void>.delayed(_delay);

    final int index = _sessions.indexWhere(
      (AttendanceSessionModel item) => item.sessionId == sessionId,
    );
    if (index == -1) {
      throw Exception('Sesi tidak ditemukan.');
    }

    final AttendanceSessionModel updated = _sessions[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    _sessions[index] = updated;
    return updated;
  }

  String _nextId() {
    _idCounter += 1;
    return 's$_idCounter';
  }
}
