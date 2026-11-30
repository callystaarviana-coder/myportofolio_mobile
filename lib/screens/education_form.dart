import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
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
  final _institution = TextEditingController();
  final _degree = TextEditingController();
  final _description = TextEditingController();
  final _startYear = TextEditingController();
  final _endYear = TextEditingController();
  bool _isCurrent = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _institution.dispose();
    _degree.dispose();
    _description.dispose();
    _startYear.dispose();
    _endYear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _institution,
                      decoration: _decoration('Nama Sekolah / Universitas'),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          _requiredText(value, maxLength: 255),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _degree,
                      decoration: _decoration('Jenjang / Program Studi'),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          _requiredText(value, maxLength: 255),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _description,
                      decoration: _decoration('Deskripsi'),
                      keyboardType: TextInputType.multiline,
                      minLines: 3,
                      maxLines: 5,
                      validator: _requiredText,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _startYear,
                      decoration: _decoration('Tahun Masuk', hint: '2025'),
                      keyboardType: TextInputType.number,
                      textInputAction: _isCurrent
                          ? TextInputAction.done
                          : TextInputAction.next,
                      validator: _validateYear,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Masih menempuh pendidikan'),
                      value: _isCurrent,
                      onChanged: (value) => setState(() => _isCurrent = value),
                    ),
                    if (!_isCurrent) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _endYear,
                        decoration: _decoration('Tahun Selesai', hint: '2029'),
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        validator: _validateEndYear,
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: Text(_isSubmitting ? 'Menyimpan…' : 'Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
    );
  }

  String? _requiredText(String? value, {int? maxLength}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Kolom ini wajib diisi.';
    if (maxLength != null && text.runes.length > maxLength) {
      return 'Maksimal $maxLength karakter.';
    }
    return null;
  }

  String? _validateYear(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Kolom ini wajib diisi.';
    if (!RegExp(r'^[0-9]{4}$').hasMatch(text) || text == '0000') {
      return 'Masukkan tahun yang valid dalam 4 digit.';
    }
    return null;
  }

  String? _validateEndYear(String? value) {
    final error = _validateYear(value);
    if (error != null) return error;

    final startYear = _startYear.text.trim();
    if (_validateYear(startYear) == null &&
        int.parse(value!.trim()) < int.parse(startYear)) {
      return 'Tahun selesai tidak boleh sebelum tahun masuk.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final education = Education(
      institution: _institution.text.trim(),
      degree: _degree.text.trim(),
      description: _description.text.trim(),
      yearStarted: int.parse(_startYear.text.trim()),
      yearEnded: _isCurrent ? null : int.parse(_endYear.text.trim()),
      isCurrent: _isCurrent,
    );

    String? token;
    setState(() => _isSubmitting = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      token = auth.token;
      if (token == null) return;

      await api.createEducation(education, token: token);
      if (!mounted) return;

      _showMessage('Edukasi berhasil ditambahkan.');
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(builder: (_) => const EducationListScreen()),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401 && token != null) {
        auth.clearSession(token);
        _showMessage('Sesi berakhir. Login ulang untuk menyimpan edukasi.');
        await ensureLoggedIn(context);
        return;
      }
      _showMessage(switch (error.statusCode) {
        400 => 'Data edukasi ditolak. Periksa kembali isian formulir.',
        403 => 'Hanya pemilik portofolio yang dapat menambahkan edukasi.',
        _ => 'Edukasi gagal disimpan (HTTP ${error.statusCode}).',
      });
    } catch (_) {
      if (mounted) _showMessage('Edukasi gagal disimpan. Periksa koneksi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), showCloseIcon: true));
  }
}
