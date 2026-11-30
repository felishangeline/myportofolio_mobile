import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  static const _categories = <String>[
    'internship',
    'research',
    'volunteer',
    'part-time',
    'full-time',
    'freelance',
  ];

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _thumbnail = TextEditingController();
  String _category = 'internship';
  bool _isOngoing = true;
  DateTime? _endedAt;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _thumbnail.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label wajib diisi.' : null;

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        !const ['http', 'https'].contains(uri.scheme)) {
      return 'Masukkan URL gambar yang valid (http atau https).';
    }
    return null;
  }

  Future<void> _chooseEndDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? now,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 20),
    );
    if (selected != null) setState(() => _endedAt = selected);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;
    setState(() => _saving = true);

    try {
      await context.read<ApiClient>().createExperience(
        Experience(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category,
          thumbnail: _thumbnail.text.trim().isEmpty
              ? null
              : _thumbnail.text.trim(),
          endedAt: _isOngoing ? null : _endedAt,
          isOngoing: _isOngoing,
        ),
        token: token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengalaman berhasil disimpan.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (mounted) await ensureLoggedIn(context);
      } else {
        final details = _readServerError(error.message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan pengalaman (HTTP ${error.statusCode})'
              '${details.isEmpty ? '' : ': $details'}',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat menghubungi server: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _readServerError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded.entries
            .map((entry) => '${entry.key}: ${entry.value}')
            .join(' • ');
      }
    } catch (_) {
      // Keep a plain-text backend message as-is.
    }
    return body.trim();
  }

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    border: const OutlineInputBorder(),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tambah Pengalaman')),
    drawer: const LeftDrawer(),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _title,
            decoration: _decoration('Judul'),
            validator: (value) => _required(value, 'Judul'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _description,
            maxLines: 4,
            decoration: _decoration('Deskripsi'),
            validator: (value) => _required(value, 'Deskripsi'),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: _decoration('Kategori'),
            items: _categories
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(value.replaceAll('-', ' ')),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _thumbnail,
            keyboardType: TextInputType.url,
            decoration: _decoration('URL Thumbnail (opsional)'),
            validator: _validateUrl,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Masih berlangsung'),
            value: _isOngoing,
            onChanged: (value) => setState(() => _isOngoing = value),
          ),
          if (!_isOngoing) ...[
            OutlinedButton.icon(
              onPressed: _chooseEndDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                _endedAt == null
                    ? 'Pilih tanggal selesai'
                    : 'Selesai: ${_endedAt!.day}/${_endedAt!.month}/${_endedAt!.year}',
              ),
            ),
            if (_endedAt == null)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Pilih tanggal selesai untuk menyimpan pengalaman ini.',
                ),
              ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving || (!_isOngoing && _endedAt == null)
                ? null
                : _submit,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_saving ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    ),
  );
}
