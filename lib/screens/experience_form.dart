import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/choices.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/form_validators.dart';
import 'package:myportofolio_mobile/widgets/api_error_handler.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/date_picker_field.dart';
import 'package:myportofolio_mobile/widgets/form_page_scaffold.dart';
import 'package:myportofolio_mobile/widgets/form_styles.dart';
import 'package:myportofolio_mobile/widgets/summary_dialog.dart';
import 'package:provider/provider.dart';

/// Form to create (or edit, when [initial] is given) an Experience through
/// the authenticated API. Fields mirror the backend `ExperienceSerializer`.
class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({this.initial, super.key});

  /// Experience being edited; null means create mode.
  final Experience? initial;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  static const int _titleMaxLength = 255; // same as models.py

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _thumbnailController;
  late final TextEditingController _startedController;
  late final TextEditingController _endedController;

  late String _category;
  DateTime? _startedAt;
  DateTime? _endedAt;
  late bool _isOngoing;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _titleController = TextEditingController(text: e?.title);
    _descriptionController = TextEditingController(text: e?.description);
    _thumbnailController = TextEditingController(text: e?.thumbnail);
    _startedController = TextEditingController(text: e?.startedAt);
    _endedController = TextEditingController(text: e?.endedAt);
    _category = e?.category ?? defaultExperienceCategory;
    _startedAt = e == null ? null : DateTime.parse(e.startedAt);
    final ended = e?.endedAt;
    _endedAt = ended == null ? null : DateTime.parse(ended);
    _isOngoing = e != null && ended == null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    _startedController.dispose();
    _endedController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final api = context.read<ApiClient>();
    final token = context.read<AuthState>().token;
    if (token == null) return;

    final initial = widget.initial;
    final thumbnail = _thumbnailController.text.trim();
    final draft = Experience(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      startedAt: FormValidators.formatDate(_startedAt!),
      endedAt: _isOngoing ? null : FormValidators.formatDate(_endedAt!),
      thumbnail: thumbnail.isEmpty ? null : thumbnail,
    );

    setState(() => _isSubmitting = true);
    try {
      final saved = initial == null
          ? await api.createExperience(draft, token: token)
          : await api.updateExperience(initial.id!, draft, token: token);
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await showSummaryDialog(
        context: context,
        title: initial == null
            ? 'Experience berhasil ditambahkan!'
            : 'Experience berhasil diperbarui!',
        rows: {
          'Judul': saved.title,
          'Deskripsi': saved.description,
          'Kategori': saved.categoryDisplay,
          'Mulai': saved.startedAt,
          'Selesai': saved.endedAt ?? 'Masih berlangsung',
          'Thumbnail': saved.thumbnail ?? '-',
        },
        onClose: () => Navigator.pop(context, true),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPageScaffold(
      title: widget.initial == null ? 'Add Experience Form' : 'Edit Experience',
      formKey: _formKey,
      onSave: _submit,
      isSubmitting: _isSubmitting,
      children: [
        paddedField(
          TextFormField(
            controller: _titleController,
            maxLength: _titleMaxLength,
            decoration: formDecoration('Judul Experience'),
            validator: (v) => FormValidators.requiredText(
              v,
              label: 'Judul',
              maxLength: _titleMaxLength,
            ),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _descriptionController,
            maxLines: 5,
            decoration: formDecoration('Deskripsi'),
            validator: (v) =>
                FormValidators.requiredText(v, label: 'Deskripsi'),
          ),
        ),
        paddedField(
          DropdownButtonFormField<String>(
            decoration: formDecoration('Kategori'),
            initialValue: _category,
            items: experienceCategories.entries
                .map(
                  (c) => DropdownMenuItem(value: c.key, child: Text(c.value)),
                )
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
          ),
        ),
        paddedField(
          DatePickerField(
            label: 'Tanggal Mulai',
            controller: _startedController,
            value: _startedAt,
            onPicked: (date) {
              setState(() => _startedAt = date);
              _startedController.text = FormValidators.formatDate(date);
            },
            validator: (_) =>
                _startedAt == null ? 'Tanggal mulai tidak boleh kosong!' : null,
          ),
        ),
        paddedField(
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Masih berlangsung'),
            value: _isOngoing,
            onChanged: (v) {
              setState(() {
                _isOngoing = v;
                if (v) {
                  _endedAt = null;
                  _endedController.clear();
                }
              });
            },
          ),
        ),
        paddedField(
          DatePickerField(
            label: 'Tanggal Selesai',
            controller: _endedController,
            value: _endedAt,
            enabled: !_isOngoing,
            onPicked: (date) {
              setState(() => _endedAt = date);
              _endedController.text = FormValidators.formatDate(date);
            },
            validator: (_) => FormValidators.endDate(
              start: _startedAt,
              end: _endedAt,
              ongoing: _isOngoing,
            ),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _thumbnailController,
            keyboardType: TextInputType.url,
            decoration: formDecoration(
              'URL Thumbnail',
              hint: 'https://... (opsional)',
            ),
            validator: FormValidators.optionalUrl,
          ),
        ),
      ],
    );
  }
}
