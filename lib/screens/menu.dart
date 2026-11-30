import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  final String npm = '2506656740';
  final String nama = 'Felisha Angeline';
  final String kelas = 'PBP D';

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final items = <ItemHomepage>[
      const ItemHomepage('Lihat Proyek', Icons.folder_open, Color(0xFFEADBC8)),
      const ItemHomepage(
        'Tambah Proyek',
        Icons.add_circle_outline,
        Color(0xFF6F4E37),
      ),
      const ItemHomepage('Lihat Pengalaman', Icons.work, Color(0xFFEADBC8)),
      const ItemHomepage(
        'Tambah Pengalaman',
        Icons.work_outline,
        Color(0xFFA47551),
      ),
      if (isLoggedIn)
        const ItemHomepage('Logout', Icons.logout, Color(0xFF6F4E37))
      else
        const ItemHomepage('Login', Icons.login, Color(0xFF8B6347)),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('MyPortfolio')),
      drawer: const LeftDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: InfoCard(title: 'NPM', content: npm),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InfoCard(title: 'Name', content: nama),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InfoCard(title: 'Class', content: kelas),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: items.map((item) => ItemCard(item)).toList(),
          ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String title;
  final String content;

  const InfoCard({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
