import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  Future<void> _openProtectedPage(BuildContext context, Widget page) async {
    Navigator.pop(context);
    if (!await ensureLoggedIn(context) || !context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final colorScheme = Theme.of(context).colorScheme;
    final iconColor = colorScheme.primary;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colorScheme.primary, colorScheme.secondary],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'MyPortfolio',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Menu navigasi aplikasi',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.home_outlined, color: iconColor),
            title: const Text('Home'),
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
          const Divider(indent: 16, endIndent: 16),
          ListTile(
            leading: Icon(Icons.folder_open, color: iconColor),
            title: const Text('Lihat Proyek'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ProjectListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.add_circle_outline, color: iconColor),
            title: const Text('Tambah Proyek'),
            onTap: () => _openProtectedPage(context, const ProjectFormPage()),
          ),
          const Divider(indent: 16, endIndent: 16),
          ListTile(
            leading: Icon(Icons.work_history_outlined, color: iconColor),
            title: const Text('Lihat Pengalaman'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ExperienceListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.work_outline, color: iconColor),
            title: const Text('Tambah Pengalaman'),
            onTap: () =>
                _openProtectedPage(context, const ExperienceFormPage()),
          ),
          const Divider(indent: 16, endIndent: 16),
          if (!isLoggedIn)
            ListTile(
              leading: Icon(Icons.login, color: iconColor),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                );
              },
            ),
          if (isLoggedIn)
            ListTile(
              leading: Icon(Icons.logout, color: iconColor),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthState>().logout();
              },
            ),
        ],
      ),
    );
  }
}
