import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Kotak pratinjau foto.
///
/// Pada Phase 2 isinya masih placeholder (dummy). Pada Phase 4C widget ini
/// dapat menerima file gambar hasil kamera.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.label,
    this.path,
    this.height = 180,
    this.icon = Icons.photo_camera_outlined,
  });

  final String label;
  final String? path;
  final double height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 40, color: AppColors.primary.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          if (path != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              path!,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.neutral),
            ),
          ],
        ],
      ),
    );
  }
}
