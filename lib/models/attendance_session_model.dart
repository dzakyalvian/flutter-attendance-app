/// Status publikasi sebuah sesi presensi.
enum SessionStatus {
  draft,
  published,
  cancelled,
  completed;

  String get label {
    switch (this) {
      case SessionStatus.draft:
        return 'Draft';
      case SessionStatus.published:
        return 'Dipublikasikan';
      case SessionStatus.cancelled:
        return 'Dibatalkan';
      case SessionStatus.completed:
        return 'Selesai';
    }
  }

  static SessionStatus fromString(String? value) {
    switch (value) {
      case 'published':
        return SessionStatus.published;
      case 'cancelled':
        return SessionStatus.cancelled;
      case 'completed':
        return SessionStatus.completed;
      default:
        return SessionStatus.draft;
    }
  }

  String get value => name;
}

/// Data sesi presensi (`attendance_sessions/{sessionId}`).
class AttendanceSessionModel {
  final String sessionId;
  final String title;
  final String description;
  final String location;

  /// Waktu kegiatan.
  final DateTime startAt;
  final DateTime endAt;

  /// Jadwal check-in.
  final DateTime checkInOpenAt;
  final DateTime checkInDeadline;
  final DateTime checkInCloseAt;

  /// Jadwal check-out.
  final DateTime checkOutOpenAt;
  final DateTime checkOutDueAt;
  final DateTime checkOutCloseAt;

  final SessionStatus status;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AttendanceSessionModel({
    required this.sessionId,
    required this.title,
    required this.description,
    required this.location,
    required this.startAt,
    required this.endAt,
    required this.checkInOpenAt,
    required this.checkInDeadline,
    required this.checkInCloseAt,
    required this.checkOutOpenAt,
    required this.checkOutDueAt,
    required this.checkOutCloseAt,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPublished => status == SessionStatus.published;

  /// Check-in hanya boleh ketika sesi Published dan berada di dalam window.
  bool isCheckInOpen(DateTime now) {
    return isPublished &&
        !now.isBefore(checkInOpenAt) &&
        !now.isAfter(checkInCloseAt);
  }

  /// Check-in setelah batas On Time akan dicatat sebagai Late.
  bool isLateWindow(DateTime now) {
    return isCheckInOpen(now) && now.isAfter(checkInDeadline);
  }

  bool isCheckOutOpen(DateTime now) {
    return isPublished &&
        !now.isBefore(checkOutOpenAt) &&
        !now.isAfter(checkOutCloseAt);
  }

  bool hasEnded(DateTime now) => now.isAfter(checkOutCloseAt);

  /// Label fase sesi untuk ditampilkan di UI.
  String phaseLabel(DateTime now) {
    switch (status) {
      case SessionStatus.draft:
        return 'Belum dipublikasikan';
      case SessionStatus.cancelled:
        return 'Sesi dibatalkan';
      case SessionStatus.completed:
        return 'Sesi selesai';
      case SessionStatus.published:
        break;
    }

    if (now.isBefore(checkInOpenAt)) return 'Akan datang';
    if (!now.isAfter(checkInDeadline)) return 'Check-in dibuka';
    if (!now.isAfter(checkInCloseAt)) return 'Check-in terlambat';
    if (now.isBefore(checkOutOpenAt)) return 'Check-in ditutup';
    if (!now.isAfter(checkOutCloseAt)) return 'Check-out dibuka';
    return 'Sesi berakhir';
  }

  AttendanceSessionModel copyWith({
    String? sessionId,
    String? title,
    String? description,
    String? location,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? checkInOpenAt,
    DateTime? checkInDeadline,
    DateTime? checkInCloseAt,
    DateTime? checkOutOpenAt,
    DateTime? checkOutDueAt,
    DateTime? checkOutCloseAt,
    SessionStatus? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceSessionModel(
      sessionId: sessionId ?? this.sessionId,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      checkInOpenAt: checkInOpenAt ?? this.checkInOpenAt,
      checkInDeadline: checkInDeadline ?? this.checkInDeadline,
      checkInCloseAt: checkInCloseAt ?? this.checkInCloseAt,
      checkOutOpenAt: checkOutOpenAt ?? this.checkOutOpenAt,
      checkOutDueAt: checkOutDueAt ?? this.checkOutDueAt,
      checkOutCloseAt: checkOutCloseAt ?? this.checkOutCloseAt,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Konversi ke Map untuk Firestore (Phase 4A).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'sessionId': sessionId,
      'title': title,
      'description': description,
      'location': location,
      'startAt': startAt,
      'endAt': endAt,
      'checkInOpenAt': checkInOpenAt,
      'checkInDeadline': checkInDeadline,
      'checkInCloseAt': checkInCloseAt,
      'checkOutOpenAt': checkOutOpenAt,
      'checkOutDueAt': checkOutDueAt,
      'checkOutCloseAt': checkOutCloseAt,
      'status': status.value,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
