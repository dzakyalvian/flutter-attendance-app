import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

/// Data dummy untuk Phase 2.
///
/// Semua waktu dibuat relatif terhadap [now] saat aplikasi dibuka, sehingga
/// window check-in/check-out selalu bisa dicoba tanpa mengubah data manual.
/// Pada Phase 3-4 data ini diganti oleh Firestore.
class DummyData {
  DummyData._();

  static final DateTime now = DateTime.now();

  static final UserModel adminUser = UserModel(
    uid: 'admin1',
    displayName: 'Admin Demo',
    email: Constants.adminEmail,
    phone: '081200000001',
    role: UserRole.admin,
    createdAt: now.subtract(const Duration(days: 60)),
  );

  static final UserModel participantUser = UserModel(
    uid: 'p1',
    displayName: 'Raka Pratama',
    email: Constants.participantEmail,
    phone: '081234567890',
    role: UserRole.participant,
    createdAt: now.subtract(const Duration(days: 45)),
  );

  static DateTime _minutesFromNow(int minutes) =>
      now.add(Duration(minutes: minutes));

  static DateTime _atDay(int dayOffset, int hour, int minute) {
    final DateTime date = now.add(Duration(days: dayOffset));
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static String _photoPath(String sessionId, String uid, String fileName) =>
      'attendance_photos/$sessionId/$uid/$fileName';

  static AttendanceRecordModel _record({
    required String sessionId,
    required String uid,
    required String name,
    required DateTime checkInAt,
    CheckInStatus checkInStatus = CheckInStatus.onTime,
    DateTime? checkOutAt,
  }) {
    return AttendanceRecordModel(
      recordId: '${sessionId}_$uid',
      sessionId: sessionId,
      participantUid: uid,
      participantName: name,
      checkInAt: checkInAt,
      checkInStatus: checkInStatus,
      checkInPhotoPath: _photoPath(sessionId, uid, 'checkin.jpg'),
      checkOutAt: checkOutAt,
      checkOutStatus: checkOutAt == null ? null : 'Completed',
      checkOutPhotoPath:
          checkOutAt == null ? null : _photoPath(sessionId, uid, 'checkout.jpg'),
      createdAt: checkInAt,
      updatedAt: checkOutAt ?? checkInAt,
    );
  }

  static final List<AttendanceSessionModel> sessions = <AttendanceSessionModel>[
    // Sesi hari ini: check-in sedang dibuka (On Time).
    AttendanceSessionModel(
      sessionId: 's1',
      title: 'Rapat Anggota Bulanan',
      description:
          'Rapat rutin bulanan untuk membahas program kerja dan evaluasi '
          'kegiatan yang telah berjalan.',
      location: 'Aula Utama',
      startAt: _minutesFromNow(-10),
      endAt: _minutesFromNow(110),
      checkInOpenAt: _minutesFromNow(-40),
      checkInDeadline: _minutesFromNow(20),
      checkInCloseAt: _minutesFromNow(60),
      checkOutOpenAt: _minutesFromNow(110),
      checkOutDueAt: _minutesFromNow(170),
      checkOutCloseAt: _minutesFromNow(230),
      status: SessionStatus.published,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(days: 3)),
    ),

    // Sesi hari ini: check-in sedang dibuka, tetapi sudah melewati deadline
    // sehingga check-in akan tercatat Late.
    AttendanceSessionModel(
      sessionId: 's2',
      title: 'Pelatihan Kepemimpinan',
      description:
          'Pelatihan soft skill untuk pengurus organisasi. Peserta wajib '
          'mengikuti seluruh rangkaian acara.',
      location: 'Ruang 201',
      startAt: _minutesFromNow(-90),
      endAt: _minutesFromNow(90),
      checkInOpenAt: _minutesFromNow(-120),
      checkInDeadline: _minutesFromNow(-30),
      checkInCloseAt: _minutesFromNow(45),
      checkOutOpenAt: _minutesFromNow(90),
      checkOutDueAt: _minutesFromNow(150),
      checkOutCloseAt: _minutesFromNow(210),
      status: SessionStatus.published,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 4)),
      updatedAt: now.subtract(const Duration(days: 4)),
    ),

    // Sesi besok: belum bisa check-in.
    AttendanceSessionModel(
      sessionId: 's3',
      title: 'Seminar Teknologi',
      description:
          'Seminar tentang perkembangan teknologi mobile dan peluang karier '
          'di bidang pengembangan aplikasi.',
      location: 'Gedung Serbaguna',
      startAt: _atDay(1, 9, 0),
      endAt: _atDay(1, 12, 0),
      checkInOpenAt: _atDay(1, 8, 0),
      checkInDeadline: _atDay(1, 8, 45),
      checkInCloseAt: _atDay(1, 9, 30),
      checkOutOpenAt: _atDay(1, 12, 0),
      checkOutDueAt: _atDay(1, 12, 30),
      checkOutCloseAt: _atDay(1, 13, 0),
      status: SessionStatus.published,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 1)),
      updatedAt: now.subtract(const Duration(days: 1)),
    ),

    // Draft: tidak boleh terlihat oleh participant.
    AttendanceSessionModel(
      sessionId: 's4',
      title: 'Workshop Desain UI/UX',
      description:
          'Workshop praktik membuat desain antarmuka aplikasi mobile yang '
          'ramah pengguna.',
      location: 'Lab Komputer 3',
      startAt: _atDay(3, 13, 0),
      endAt: _atDay(3, 16, 0),
      checkInOpenAt: _atDay(3, 12, 30),
      checkInDeadline: _atDay(3, 13, 0),
      checkInCloseAt: _atDay(3, 13, 30),
      checkOutOpenAt: _atDay(3, 16, 0),
      checkOutDueAt: _atDay(3, 16, 30),
      checkOutCloseAt: _atDay(3, 17, 0),
      status: SessionStatus.draft,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(hours: 5)),
      updatedAt: now.subtract(const Duration(hours: 5)),
    ),

    // Sesi kemarin: peserta sudah check-in dan check-out (Completed).
    AttendanceSessionModel(
      sessionId: 's5',
      title: 'Kegiatan Sosial',
      description:
          'Bakti sosial bersama warga sekitar. Peserta berkumpul di titik '
          'yang telah ditentukan.',
      location: 'Balai Desa',
      startAt: _atDay(-1, 8, 0),
      endAt: _atDay(-1, 11, 0),
      checkInOpenAt: _atDay(-1, 7, 30),
      checkInDeadline: _atDay(-1, 8, 0),
      checkInCloseAt: _atDay(-1, 8, 30),
      checkOutOpenAt: _atDay(-1, 11, 0),
      checkOutDueAt: _atDay(-1, 11, 15),
      checkOutCloseAt: _atDay(-1, 11, 45),
      status: SessionStatus.completed,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 6)),
      updatedAt: now.subtract(const Duration(days: 1)),
    ),

    // Sesi yang dibatalkan.
    AttendanceSessionModel(
      sessionId: 's6',
      title: 'Lomba Internal',
      description:
          'Lomba antar divisi yang dibatalkan karena benturan jadwal dengan '
          'kegiatan lain.',
      location: 'Lapangan Utama',
      startAt: _atDay(-2, 9, 0),
      endAt: _atDay(-2, 12, 0),
      checkInOpenAt: _atDay(-2, 8, 30),
      checkInDeadline: _atDay(-2, 9, 0),
      checkInCloseAt: _atDay(-2, 9, 30),
      checkOutOpenAt: _atDay(-2, 12, 0),
      checkOutDueAt: _atDay(-2, 12, 30),
      checkOutCloseAt: _atDay(-2, 13, 0),
      status: SessionStatus.cancelled,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 8)),
      updatedAt: now.subtract(const Duration(days: 3)),
    ),

    // Sesi 2 hari lalu: peserta check-in tetapi tidak check-out.
    // Status turunannya menjadi Missing Checkout.
    AttendanceSessionModel(
      sessionId: 's7',
      title: 'Evaluasi Bulanan',
      description:
          'Evaluasi capaian program bulan lalu bersama seluruh anggota.',
      location: 'Ruang Rapat 2',
      startAt: _atDay(-2, 13, 0),
      endAt: _atDay(-2, 15, 0),
      checkInOpenAt: _atDay(-2, 12, 30),
      checkInDeadline: _atDay(-2, 13, 0),
      checkInCloseAt: _atDay(-2, 13, 30),
      checkOutOpenAt: _atDay(-2, 15, 0),
      checkOutDueAt: _atDay(-2, 15, 15),
      checkOutCloseAt: _atDay(-2, 15, 30),
      status: SessionStatus.completed,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 9)),
      updatedAt: now.subtract(const Duration(days: 2)),
    ),

    // Sesi 5 hari lalu: participant check-in terlambat.
    AttendanceSessionModel(
      sessionId: 's8',
      title: 'Kelas Reguler 1',
      description: 'Kelas rutin mingguan untuk seluruh peserta.',
      location: 'Ruang 105',
      startAt: _atDay(-5, 9, 0),
      endAt: _atDay(-5, 11, 0),
      checkInOpenAt: _atDay(-5, 8, 30),
      checkInDeadline: _atDay(-5, 9, 0),
      checkInCloseAt: _atDay(-5, 9, 30),
      checkOutOpenAt: _atDay(-5, 11, 0),
      checkOutDueAt: _atDay(-5, 11, 15),
      checkOutCloseAt: _atDay(-5, 11, 45),
      status: SessionStatus.completed,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 12)),
      updatedAt: now.subtract(const Duration(days: 5)),
    ),

    // Sesi 7 hari lalu: participant hadir tepat waktu.
    AttendanceSessionModel(
      sessionId: 's9',
      title: 'Kelas Reguler 2',
      description: 'Kelas rutin mingguan dengan materi lanjutan.',
      location: 'Ruang 105',
      startAt: _atDay(-7, 9, 0),
      endAt: _atDay(-7, 11, 0),
      checkInOpenAt: _atDay(-7, 8, 30),
      checkInDeadline: _atDay(-7, 9, 0),
      checkInCloseAt: _atDay(-7, 9, 30),
      checkOutOpenAt: _atDay(-7, 11, 0),
      checkOutDueAt: _atDay(-7, 11, 15),
      checkOutCloseAt: _atDay(-7, 11, 45),
      status: SessionStatus.completed,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(days: 14)),
      updatedAt: now.subtract(const Duration(days: 7)),
    ),

    // Sesi hari ini yang sedang berjalan: participant demo sudah check-in
    // terlambat sehingga riwayat menampilkan status Late.
    AttendanceSessionModel(
      sessionId: 's10',
      title: 'Briefing Pagi',
      description:
          'Briefing singkat sebelum kegiatan dimulai. Peserta diharapkan '
          'hadir tepat waktu.',
      location: 'Ruang Rapat 1',
      startAt: _minutesFromNow(-60),
      endAt: _minutesFromNow(60),
      checkInOpenAt: _minutesFromNow(-90),
      checkInDeadline: _minutesFromNow(-40),
      checkInCloseAt: _minutesFromNow(20),
      checkOutOpenAt: _minutesFromNow(60),
      checkOutDueAt: _minutesFromNow(90),
      checkOutCloseAt: _minutesFromNow(120),
      status: SessionStatus.published,
      createdBy: 'admin1',
      createdAt: now.subtract(const Duration(hours: 12)),
      updatedAt: now.subtract(const Duration(hours: 12)),
    ),
  ];

  static final List<AttendanceRecordModel> records = <AttendanceRecordModel>[
    // Sesi aktif hari ini (s1) diisi beberapa peserta lain untuk monitoring.
    _record(
      sessionId: 's1',
      uid: 'u2',
      name: 'Ayu Lestari',
      checkInAt: _minutesFromNow(-20),
    ),
    _record(
      sessionId: 's1',
      uid: 'u3',
      name: 'Budi Santoso',
      checkInAt: _minutesFromNow(-5),
    ),

    // Sesi aktif hari ini (s2): satu On Time dan satu Late.
    _record(
      sessionId: 's2',
      uid: 'u4',
      name: 'Citra Dewi',
      checkInAt: _minutesFromNow(-15),
      checkInStatus: CheckInStatus.late,
    ),
    _record(
      sessionId: 's2',
      uid: 'u5',
      name: 'Dian Pratama',
      checkInAt: _minutesFromNow(-70),
    ),

    // Sesi aktif (s10): participant demo check-in terlambat dan belum
    // check-out, sehingga status turunannya Late.
    _record(
      sessionId: 's10',
      uid: 'p1',
      name: 'Raka Pratama',
      checkInAt: _minutesFromNow(-50),
      checkInStatus: CheckInStatus.late,
    ),
    _record(
      sessionId: 's10',
      uid: 'u2',
      name: 'Ayu Lestari',
      checkInAt: _minutesFromNow(-70),
    ),

    // Riwayat participant demo (p1).
    _record(
      sessionId: 's5',
      uid: 'p1',
      name: 'Raka Pratama',
      checkInAt: _atDay(-1, 7, 55),
      checkOutAt: _atDay(-1, 11, 5),
    ),
    _record(
      sessionId: 's7',
      uid: 'p1',
      name: 'Raka Pratama',
      checkInAt: _atDay(-2, 12, 55),
    ),
    _record(
      sessionId: 's8',
      uid: 'p1',
      name: 'Raka Pratama',
      checkInAt: _atDay(-5, 9, 10),
      checkInStatus: CheckInStatus.late,
      checkOutAt: _atDay(-5, 11, 5),
    ),
    _record(
      sessionId: 's9',
      uid: 'p1',
      name: 'Raka Pratama',
      checkInAt: _atDay(-7, 8, 50),
      checkOutAt: _atDay(-7, 11, 2),
    ),

    // Data peserta lain pada sesi lampau untuk monitoring admin.
    _record(
      sessionId: 's5',
      uid: 'u2',
      name: 'Ayu Lestari',
      checkInAt: _atDay(-1, 7, 50),
      checkOutAt: _atDay(-1, 11, 2),
    ),
    _record(
      sessionId: 's5',
      uid: 'u3',
      name: 'Budi Santoso',
      checkInAt: _atDay(-1, 8, 10),
      checkInStatus: CheckInStatus.late,
      checkOutAt: _atDay(-1, 11, 10),
    ),
    _record(
      sessionId: 's7',
      uid: 'u2',
      name: 'Ayu Lestari',
      checkInAt: _atDay(-2, 12, 50),
    ),
    _record(
      sessionId: 's8',
      uid: 'u3',
      name: 'Budi Santoso',
      checkInAt: _atDay(-5, 8, 55),
      checkOutAt: _atDay(-5, 11, 3),
    ),
  ];
}
