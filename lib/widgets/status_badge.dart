import 'package:material_ui/material_ui.dart';

import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../utils/app_theme.dart';

/// Warna untuk setiap status kehadiran.
Color colorForAttendanceState(AttendanceState state) {
  switch (state) {
    case AttendanceState.onTime:
      return AppColors.success;
    case AttendanceState.late:
      return AppColors.warning;
    case AttendanceState.missingCheckout:
      return AppColors.danger;
    case AttendanceState.completed:
      return AppColors.info;
  }
}

/// Ikon untuk setiap status kehadiran.
IconData iconForAttendanceState(AttendanceState state) {
  switch (state) {
    case AttendanceState.onTime:
      return Icons.check_circle_outline;
    case AttendanceState.late:
      return Icons.schedule;
    case AttendanceState.missingCheckout:
      return Icons.error_outline;
    case AttendanceState.completed:
      return Icons.task_alt;
  }
}

/// Badge kecil untuk menampilkan status sesi atau kehadiran.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  factory StatusBadge.session(SessionStatus status) {
    switch (status) {
      case SessionStatus.draft:
        return const StatusBadge(
          label: 'Draft',
          color: AppColors.neutral,
          icon: Icons.edit_note,
        );
      case SessionStatus.published:
        return const StatusBadge(
          label: 'Dipublikasikan',
          color: AppColors.success,
          icon: Icons.campaign_outlined,
        );
      case SessionStatus.cancelled:
        return const StatusBadge(
          label: 'Dibatalkan',
          color: AppColors.danger,
          icon: Icons.cancel_outlined,
        );
      case SessionStatus.completed:
        return const StatusBadge(
          label: 'Selesai',
          color: AppColors.info,
          icon: Icons.task_alt,
        );
    }
  }

  factory StatusBadge.attendance(AttendanceState state) {
    return StatusBadge(
      label: state.label,
      color: colorForAttendanceState(state),
      icon: iconForAttendanceState(state),
    );
  }

  factory StatusBadge.checkIn(CheckInStatus status) {
    return StatusBadge(
      label: status.label,
      color: status == CheckInStatus.onTime
          ? AppColors.success
          : AppColors.warning,
      icon: status == CheckInStatus.onTime
          ? Icons.check_circle_outline
          : Icons.schedule,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
