import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/empty_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});

  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  late Future<List<Experience>> _experiencesFuture;

  @override
  void initState() {
    super.initState();
    _experiencesFuture = context.read<ApiClient>().getExperiences();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getExperiences();
    setState(() => _experiencesFuture = future);
    await future;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pengalaman')),
    drawer: const LeftDrawer(),
    body: FutureBuilder<List<Experience>>(
      future: _experiencesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.hasError
            ? const <Experience>[]
            : (snapshot.data ?? const <Experience>[]);
        if (items.isEmpty) {
          return EmptyStateView(
            icon: Icons.work_off_outlined,
            title: 'Koleksi pengalaman kosong',
            onRefresh: _reload,
          );
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final experience = items[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(experience.title),
                  subtitle: Text(
                    '${experience.category} • '
                    '${experience.startedAt == null ? '' : _formatDate(experience.startedAt!)}'
                    '${experience.isOngoing ? '–Sekarang' : '–${experience.endedAt == null ? '' : _formatDate(experience.endedAt!)}'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ExperienceDetailScreen(experience: experience),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});
  final Experience experience;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Pengalaman')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _DetailField(label: 'Judul', value: experience.title),
        _DetailField(label: 'Deskripsi', value: experience.description),
        _DetailField(label: 'Kategori', value: experience.category),
        _DetailField(
          label: 'Mulai',
          value: experience.startedAt == null
              ? '—'
              : _formatDate(experience.startedAt!),
        ),
        _DetailField(
          label: 'Selesai',
          value: experience.isOngoing
              ? 'Masih berlangsung'
              : experience.endedAt == null
              ? '—'
              : _formatDate(experience.endedAt!),
        ),
        if (experience.thumbnail?.isNotEmpty ?? false) ...[
          Text('Thumbnail', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          SelectableText(experience.thumbnail!),
        ],
        if (experience.id != null)
          _DetailField(label: 'ID', value: experience.id!),
        _DetailField(label: 'Jumlah bintang', value: '${experience.starCount}'),
      ],
    ),
  );
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        SelectableText(value),
      ],
    ),
  );
}

String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
