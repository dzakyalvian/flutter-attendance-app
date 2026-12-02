import 'package:material_ui/material_ui.dart';

import '../../../utils/app_theme.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/photo_box.dart';

/// Pratinjau foto sebelum presensi dikirim (FR-29, FR-38).
class PhotoPreviewScreen extends StatelessWidget {
  const PhotoPreviewScreen({
    super.key,
    required this.title,
    required this.sessionTitle,
    required this.photoLabel,
    required this.photoPath,
    required this.confirmLabel,
  });

  final String title;
  final String sessionTitle;
  final String photoLabel;
  final String photoPath;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                sessionTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Periksa foto sebelum mengirim presensi.',
                style: TextStyle(fontSize: 12.5, color: AppColors.neutral),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: PhotoBox(
                  label: photoLabel,
                  path: photoPath,
                  height: double.infinity,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Foto masih berupa simulasi (Phase 2).',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.neutral.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: confirmLabel,
                icon: Icons.send_outlined,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Ambil Ulang',
                variant: AppButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
