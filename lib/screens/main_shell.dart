import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import 'admin/attendance/monitoring_screen.dart';
import 'admin/dashboard_screen.dart';
import 'admin/sessions/session_list_screen.dart';
import 'participant/dashboard_screen.dart';
import 'participant/history/attendance_history_screen.dart';
import 'participant/sessions/available_sessions_screen.dart';
import 'profile/profile_screen.dart';

/// Kerangka utama aplikasi: bottom navigation sesuai role pengguna.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.user});

  final UserModel user;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = widget.user.role == UserRole.admin;

    final List<Widget> screens = isAdmin
        ? <Widget>[
            AdminDashboardScreen(user: widget.user),
            SessionListScreen(user: widget.user),
            const AdminMonitoringScreen(),
            ProfileScreen(user: widget.user),
          ]
        : <Widget>[
            ParticipantDashboardScreen(user: widget.user),
            AvailableSessionsScreen(user: widget.user),
            AttendanceHistoryScreen(user: widget.user),
            ProfileScreen(user: widget.user),
          ];

    final List<NavigationDestination> destinations = isAdmin
        ? const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note),
              label: 'Sesi',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Monitoring',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ]
        : const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_available_outlined),
              selectedIcon: Icon(Icons.event_available),
              label: 'Sesi',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ];

    return Scaffold(
      // Layar aktif dibuat ulang setiap pindah tab agar data selalu segar
      // (misalnya riwayat setelah check-in). Pada Phase 3-4 data berasal dari
      // Firestore sehingga pola ini tetap mudah dipahami.
      body: screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int index) => setState(() => _index = index),
        destinations: destinations,
      ),
    );
  }
}
