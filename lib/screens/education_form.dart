import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _institutionController = TextEditingController();
  final _programController = TextEditingController();
  final _startYearController = TextEditingController();
  final _endYearController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _institutionController.dispose();
    _programController.dispose();
    _startYearController.dispose();
    _endYearController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi.';
    }
    if (value.trim().length < 2) {
      return '$fieldName minimal terdiri dari 2 karakter.';
    }
    return null;
  }

  String? _yearValidator(String? value, {bool optional = false}) {
    final yearText = value?.trim() ?? '';
    if (optional && yearText.isEmpty) return null;
    if (yearText.isEmpty) return 'Tahun mulai wajib diisi.';
    if (yearText.length != 4 || int.tryParse(yearText) == null) {
      return 'Masukkan tahun dengan 4 angka.';
    }

    final year = int.parse(yearText);
    final currentYear = DateTime.now().year;
    if (year < 1950 || year > currentYear + 10) {
      return 'Tahun harus antara 1950 dan ${currentYear + 10}.';
    }

    if (optional) {
      final startYear = int.tryParse(_startYearController.text.trim());
      if (startYear != null && year < startYear) {
        return 'Tahun selesai tidak boleh sebelum tahun mulai.';
      }
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;
    setState(() => _saving = true);

    try {
      await context.read<ApiClient>().createEducation(
        Education(
          institution: _institutionController.text.trim(),
          program: _programController.text.trim(),
          startYear: int.parse(_startYearController.text.trim()),
          endYear: _endYearController.text.trim().isEmpty
              ? null
              : int.parse(_endYearController.text.trim()),
        ),
        token: token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edukasi berhasil disimpan.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (mounted) await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan edukasi (HTTP ${error.statusCode}).',
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat terhubung ke server. Periksa koneksi dan URL API.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Edukasi')),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _institutionController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    'Nama Institusi',
                    hint: 'Contoh: Universitas Indonesia',
                  ),
                  validator: (value) =>
                      _requiredValidator(value, 'Nama institusi'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _programController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    'Program atau Gelar',
                    hint: 'Contoh: Ilmu Komputer',
                  ),
                  validator: (value) =>
                      _requiredValidator(value, 'Program atau gelar'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _startYearController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Tahun Mulai'),
                  validator: _yearValidator,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _endYearController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration(
                    'Tahun Selesai (opsional)',
                    hint: 'Kosongkan jika masih berlangsung',
                  ),
                  validator: (value) => _yearValidator(value, optional: true),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Menyimpan...' : 'Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
    );
  }
}
