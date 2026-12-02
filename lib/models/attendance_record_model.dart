import 'attendance_session_model.dart';

/// Status check-in berdasarkan jadwal sesi.
enum CheckInStatus {
  onTime,
  late;

  String get label => this == CheckInStatus.onTime ? 'On Time' : 'Late';

  static CheckInStatus fromString(String? value) {
    return value == 'late' ? CheckInStatus.late : CheckInStatus.onTime;
  }

  String get value => name;
}

/// Status kehadiran yang ditampilkan ke pengguna.
///
/// `missingCheckout` tidak disimpan di database; nilainya diturunkan
/// (derived) dari jadwal check-out sesi.
enum AttendanceState {
  onTime,
  late,
  missingCheckout,
  completed;

  String get label {
    switch (this) {
      case AttendanceState.onTime:
        return 'On Time';
      case AttendanceState.late:
        return 'Late';
      case AttendanceState.missingCheckout:
        return 'Missing Checkout';
      case AttendanceState.completed:
        return 'Completed';
    }
  }
}

/// Data presensi peserta (`attendance_records/{sessionId}_{uid}`).
class AttendanceRecordModel {
  final String recordId;
  final String sessionId;
  final String participantUid;
  final String participantName;

  final DateTime checkInAt;
  final CheckInStatus checkInStatus;
  final String checkInPhotoPath;

  final DateTime? checkOutAt;
  final String? checkOutStatus;
  final String? checkOutPhotoPath;

  final DateTime createdAt;
  final DateTime updatedAt;

  const AttendanceRecordModel({
    required this.recordId,
    required this.sessionId,
    required this.participantUid,
    required this.participantName,
    required this.checkInAt,
    required this.checkInStatus,
    required this.checkInPhotoPath,
    this.checkOutAt,
    this.checkOutStatus,
    this.checkOutPhotoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasCheckedOut => checkOutAt != null;

  /// Status akhir kehadiran untuk ditampilkan.
  ///
  /// - Completed: sudah check-out.
  /// - Missing Checkout: belum check-out setelah window check-out ditutup.
  /// - On Time / Late: mengikuti status check-in.
  AttendanceState stateFor(AttendanceSessionModel session, DateTime now) {
    if (hasCheckedOut) return AttendanceState.completed;
    if (now.isAfter(session.checkOutCloseAt)) {
      return AttendanceState.missingCheckout;
    }
    return checkInStatus == CheckInStatus.onTime
        ? AttendanceState.onTime
        : AttendanceState.late;
  }

  AttendanceRecordModel copyWith({
    String? recordId,
    String? sessionId,
    String? participantUid,
    String? participantName,
    DateTime? checkInAt,
    CheckInStatus? checkInStatus,
    String? checkInPhotoPath,
    DateTime? checkOutAt,
    String? checkOutStatus,
    String? checkOutPhotoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceRecordModel(
      recordId: recordId ?? this.recordId,
      sessionId: sessionId ?? this.sessionId,
      participantUid: participantUid ?? this.participantUid,
      participantName: participantName ?? this.participantName,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInStatus: checkInStatus ?? this.checkInStatus,
      checkInPhotoPath: checkInPhotoPath ?? this.checkInPhotoPath,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutStatus: checkOutStatus ?? this.checkOutStatus,
      checkOutPhotoPath: checkOutPhotoPath ?? this.checkOutPhotoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Konversi ke Map untuk Firestore (Phase 4D).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'recordId': recordId,
      'sessionId': sessionId,
      'participantUid': participantUid,
      'participantName': participantName,
      'checkInAt': checkInAt,
      'checkInStatus': checkInStatus.value,
      'checkInPhotoPath': checkInPhotoPath,
      'checkOutAt': checkOutAt,
      'checkOutStatus': checkOutStatus,
      'checkOutPhotoPath': checkOutPhotoPath,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
