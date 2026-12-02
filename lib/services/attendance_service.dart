import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../models/user_model.dart';
import 'dummy_data.dart';

/// Service presensi (sementara memakai data dummy).
///
/// Aturan penting yang tetap dipakai pada Phase 4D:
/// - Satu peserta hanya punya satu record per sesi.
/// - Check-out hanya boleh setelah check-in.
/// - Waktu check-in/check-out divalidasi terhadap jadwal sesi.
class AttendanceService {
  AttendanceService._();

  static final AttendanceService instance = AttendanceService._();

  static const Duration _delay = Duration(milliseconds: 400);

  final List<AttendanceRecordModel> _records =
      List<AttendanceRecordModel>.of(DummyData.records);

  Future<List<AttendanceRecordModel>> fetchAll() async {
    await Future<void>.delayed(_delay);
    return List<AttendanceRecordModel>.of(_records);
  }

  Future<List<AttendanceRecordModel>> fetchForParticipant(String uid) async {
    await Future<void>.delayed(_delay);
    final List<AttendanceRecordModel> result = _records
        .where((AttendanceRecordModel record) => record.participantUid == uid)
        .toList();
    result.sort(
      (AttendanceRecordModel a, AttendanceRecordModel b) =>
          b.checkInAt.compareTo(a.checkInAt),
    );
    return result;
  }

  Future<List<AttendanceRecordModel>> fetchForSession(String sessionId) async {
    await Future<void>.delayed(_delay);
    final List<AttendanceRecordModel> result = _records
        .where((AttendanceRecordModel record) => record.sessionId == sessionId)
        .toList();
    result.sort(
      (AttendanceRecordModel a, AttendanceRecordModel b) =>
          a.checkInAt.compareTo(b.checkInAt),
    );
    return result;
  }

  /// Mencari record milik peserta pada satu sesi.
  AttendanceRecordModel? findRecord(String sessionId, String uid) {
    for (final AttendanceRecordModel record in _records) {
      if (record.sessionId == sessionId && record.participantUid == uid) {
        return record;
      }
    }
    return null;
  }

  Future<AttendanceRecordModel> checkIn({
    required AttendanceSessionModel session,
    required UserModel user,
    required String photoPath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final DateTime now = DateTime.now();

    if (session.status != SessionStatus.published) {
      throw Exception('Sesi ini tidak tersedia untuk check-in.');
    }
    if (!session.isCheckInOpen(now)) {
      throw Exception('Check-in sedang tidak dibuka.');
    }
    if (findRecord(session.sessionId, user.uid) != null) {
      throw Exception('Anda sudah melakukan check-in pada sesi ini.');
    }

    final CheckInStatus status = now.isAfter(session.checkInDeadline)
        ? CheckInStatus.late
        : CheckInStatus.onTime;

    final AttendanceRecordModel record = AttendanceRecordModel(
      // ID deterministik mencegah duplikasi pada level data.
      recordId: '${session.sessionId}_${user.uid}',
      sessionId: session.sessionId,
      participantUid: user.uid,
      participantName: user.displayName,
      checkInAt: now,
      checkInStatus: status,
      checkInPhotoPath: photoPath,
      createdAt: now,
      updatedAt: now,
    );

    _records.add(record);
    return record;
  }

  Future<AttendanceRecordModel> checkOut({
    required AttendanceSessionModel session,
    required UserModel user,
    required String photoPath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final DateTime now = DateTime.now();
    final AttendanceRecordModel? record = findRecord(
      session.sessionId,
      user.uid,
    );

    if (record == null) {
      throw Exception('Anda belum melakukan check-in pada sesi ini.');
    }
    if (record.hasCheckedOut) {
      throw Exception('Anda sudah melakukan check-out pada sesi ini.');
    }
    if (!session.isCheckOutOpen(now)) {
      throw Exception('Check-out sedang tidak dibuka.');
    }

    final AttendanceRecordModel updated = record.copyWith(
      checkOutAt: now,
      checkOutStatus: 'Completed',
      checkOutPhotoPath: photoPath,
      updatedAt: now,
    );

    final int index = _records.indexWhere(
      (AttendanceRecordModel item) => item.recordId == record.recordId,
    );
    _records[index] = updated;
    return updated;
  }
}
