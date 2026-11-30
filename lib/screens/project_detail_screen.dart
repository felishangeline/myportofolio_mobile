import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});
  final Project project;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (project.projectImageUrl.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                project.projectImageUrl,
                height: 220,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          _ProjectDetailSection(label: 'Title', value: project.title),
          _ProjectDetailSection(label: 'Tech stack', value: project.techStack),
          _ProjectDetailSection(
            label: 'Description',
            value: project.description,
          ),
          if (project.projectUrl.isNotEmpty)
            _ProjectDetailSection(
              label: 'Project URL',
              value: project.projectUrl,
              valueColor: colorScheme.primary,
            ),
        ],
      ),
    );
  }
}

class _ProjectDetailSection extends StatelessWidget {
  const _ProjectDetailSection({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              value,
              style: valueColor != null ? TextStyle(color: valueColor) : null,
            ),
          ],
        ),
      ),
    );
  }
}
