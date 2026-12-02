import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../widgets/state_views.dart';
import '../screens/auth/login_screen.dart';
import '../screens/main_shell.dart';

/// Menentukan layar awal berdasarkan status login pengguna.
///
/// Pada Phase 3 stream ini berasal dari Firebase Authentication.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late final Stream<UserModel?> _authStream =
      AuthService.instance.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _authStream,
      builder: (BuildContext context, AsyncSnapshot<UserModel?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: LoadingView(message: 'Memeriksa sesi...'),
          );
        }

        final UserModel? user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }
        return MainShell(user: user);
      },
    );
  }
}
