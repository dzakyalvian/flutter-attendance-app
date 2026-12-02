import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Logo aplikasi sederhana (ikon di dalam kotak membulat).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.16)
            : AppColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(size * 0.28)),
      ),
      child: Icon(
        Icons.fact_check_rounded,
        size: size * 0.5,
        color: Colors.white,
      ),
    );
  }
}
