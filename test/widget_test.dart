import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_attendance_app/main.dart';
import 'package:flutter_attendance_app/screens/main_shell.dart';
import 'package:flutter_attendance_app/services/dummy_data.dart';
import 'package:flutter_attendance_app/utils/app_theme.dart';
import 'package:flutter_attendance_app/models/attendance_record_model.dart';
import 'package:flutter_attendance_app/models/attendance_session_model.dart';
import 'package:flutter_attendance_app/utils/validators.dart';
import 'package:flutter_attendance_app/widgets/status_badge.dart';

void main() {
  group('Validators', () {
    test('email menolak format tidak valid', () {
      expect(Validators.email('bukan-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
    });

    test('password minimal 6 karakter', () {
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('phone opsional tetapi divalidasi jika diisi', () {
      expect(Validators.phone(''), isNull);
      expect(Validators.phone('081234567890'), isNull);
      expect(Validators.phone('123'), isNotNull);
    });

    test('confirmPassword harus sama', () {
      expect(Validators.confirmPassword('abcdef', 'abcdef'), isNull);
      expect(Validators.confirmPassword('abcdef', 'abcdeg'), isNotNull);
    });
  });

  group('AttendanceState', () {
    final DateTime now = DateTime(2026, 12, 2, 10, 0);

    AttendanceSessionModel session({required DateTime checkOutCloseAt}) {
      return AttendanceSessionModel(
        sessionId: 's1',
        title: 'Sesi Uji',
        description: 'Deskripsi',
        location: 'Ruang 1',
        startAt: now.subtract(const Duration(hours: 2)),
        endAt: now.add(const Duration(hours: 2)),
        checkInOpenAt: now.subtract(const Duration(hours: 2)),
        checkInDeadline: now.subtract(const Duration(hours: 1)),
        checkInCloseAt: now.subtract(const Duration(minutes: 30)),
        checkOutOpenAt: now.add(const Duration(hours: 1)),
        checkOutDueAt: now.add(const Duration(hours: 2)),
        checkOutCloseAt: checkOutCloseAt,
        status: SessionStatus.published,
        createdBy: 'admin1',
        createdAt: now,
        updatedAt: now,
      );
    }

    AttendanceRecordModel record({
      CheckInStatus status = CheckInStatus.onTime,
      DateTime? checkOutAt,
    }) {
      return AttendanceRecordModel(
        recordId: 's1_p1',
        sessionId: 's1',
        participantUid: 'p1',
        participantName: 'Raka Pratama',
        checkInAt: now.subtract(const Duration(hours: 1)),
        checkInStatus: status,
        checkInPhotoPath: 'attendance_photos/s1/p1/checkin.jpg',
        checkOutAt: checkOutAt,
        createdAt: now,
        updatedAt: now,
      );
    }

    test('check-in on time tanpa checkout berstatus On Time', () {
      final AttendanceSessionModel s = session(
        checkOutCloseAt: now.add(const Duration(hours: 3)),
      );
      expect(record().stateFor(s, now), AttendanceState.onTime);
    });

    test('check-in late tanpa checkout berstatus Late', () {
      final AttendanceSessionModel s = session(
        checkOutCloseAt: now.add(const Duration(hours: 3)),
      );
      expect(
        record(status: CheckInStatus.late).stateFor(s, now),
        AttendanceState.late,
      );
    });

    test('checkout selesai berstatus Completed', () {
      final AttendanceSessionModel s = session(
        checkOutCloseAt: now.add(const Duration(hours: 3)),
      );
      expect(
        record(checkOutAt: now).stateFor(s, now),
        AttendanceState.completed,
      );
    });

    test('belum checkout setelah window ditutup berstatus Missing Checkout', () {
      final AttendanceSessionModel s = session(
        checkOutCloseAt: now.subtract(const Duration(minutes: 1)),
      );
      expect(
        record().stateFor(s, now),
        AttendanceState.missingCheckout,
      );
    });
  });

  testWidgets('StatusBadge menampilkan label On Time', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusBadge.attendance(AttendanceState.onTime),
        ),
      ),
    );

    expect(find.text('On Time'), findsOneWidget);
  });

  testWidgets('Splash screen mengarah ke halaman login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AttendanceApp());
    expect(find.text('Attendance App'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang'), findsOneWidget);
  });

  group('Dashboard dengan data dummy', () {
    setUpAll(() async {
      await initializeDateFormatting('id');
    });

    testWidgets('Dashboard participant tampil', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MainShell(user: DummyData.participantUser),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Halo, Raka'), findsOneWidget);
      expect(find.text('Sesi Hari Ini'), findsOneWidget);
    });

    testWidgets('Dashboard admin tampil', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MainShell(user: DummyData.adminUser),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Admin'), findsOneWidget);
      expect(find.text('Belum Checkout'), findsOneWidget);
    });
  });
}
