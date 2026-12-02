import 'package:material_ui/material_ui.dart';

import '../../../models/attendance_session_model.dart';
import '../../../models/user_model.dart';
import '../../../services/attendance_service.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/error_helper.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/photo_box.dart';
import 'photo_preview_screen.dart';

/// Halaman check-out participant.
///
/// Phase 2: foto masih berupa placeholder. Pengambilan foto kamera
/// sesungguhnya diimplementasikan pada Phase 4C.
class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({
    super.key,
    required this.session,
    required this.user,
  });

  final AttendanceSessionModel session;
  final UserModel user;

  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  bool _photoTaken = false;
  bool _isSubmitting = false;

  String get _photoPath =>
      'attendance_photos/${widget.session.sessionId}/${widget.user.uid}/'
      'checkout.jpg';

  Future<void> _submit() async {
    final bool? confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PhotoPreviewScreen(
          title: 'Preview Check-out',
          sessionTitle: widget.session.title,
          photoLabel: 'Foto bukti check-out',
          photoPath: _photoPath,
          confirmLabel: 'Kirim Check-out',
        ),
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _isSubmitting = true);
    try {
      await AttendanceService.instance.checkOut(
        session: widget.session,
        user: widget.user,
        photoPath: _photoPath,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(readableError(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final bool isOpen = widget.session.isCheckOutOpen(now);

    final String statusMessage;
    final IconData statusIcon;
    final Color statusColor;
    if (!isOpen) {
      statusMessage = now.isBefore(widget.session.checkOutOpenAt)
          ? 'Check-out belum dibuka.'
          : 'Check-out sudah ditutup.';
      statusIcon = Icons.lock_clock;
      statusColor = AppColors.neutral;
    } else {
      statusMessage =
          'Check-out akan disimpan dan status kehadiran Anda menjadi '
          'Completed.';
      statusIcon = Icons.info_outline;
      statusColor = AppColors.info;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Check-out')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.session.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.session.location} • '
                    '${widget.session.phaseLabel(now)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.neutral,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Icon(statusIcon, color: statusColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      statusMessage,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          PhotoBox(
            label: _photoTaken
                ? 'Foto berhasil diambil (dummy)'
                : 'Belum ada foto',
            path: _photoTaken ? _photoPath : null,
            icon: Icons.logout,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: _photoTaken ? 'Ganti Foto' : 'Ambil Foto',
            icon: Icons.photo_camera_outlined,
            variant: AppButtonVariant.outline,
            onPressed: _isSubmitting
                ? null
                : () => setState(() => _photoTaken = true),
          ),
          const SizedBox(height: 10),
          Text(
            'Phase 2: kamera belum aktif. Tombol di atas hanya mensimulasikan '
            'foto. Integrasi kamera dilakukan pada Phase 4C.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.neutral.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Kirim Check-out',
            icon: Icons.send_outlined,
            isLoading: _isSubmitting,
            onPressed: _photoTaken && isOpen && !_isSubmitting
                ? _submit
                : null,
          ),
        ],
      ),
    );
  }
}
