import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/models/choices.dart';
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

/// Form to create (or edit, when [initial] is given) an Achievement through
/// the authenticated API. Fields mirror the backend `AchievementSerializer`.
class AchievementFormPage extends StatefulWidget {
  const AchievementFormPage({this.initial, super.key});

  /// Achievement being edited; null means create mode.
  final Achievement? initial;

  @override
  State<AchievementFormPage> createState() => _AchievementFormPageState();
}

class _AchievementFormPageState extends State<AchievementFormPage> {
  static const int _maxLength = 255; // same as models.py

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _issuerController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _certificateController;
  late final TextEditingController _dateController;

  late String _level;
  DateTime? _dateAchieved;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final a = widget.initial;
    _titleController = TextEditingController(text: a?.title);
    _issuerController = TextEditingController(text: a?.issuer);
    _descriptionController = TextEditingController(text: a?.description);
    _certificateController = TextEditingController(text: a?.certificateUrl);
    _dateController = TextEditingController(text: a?.dateAchieved);
    _level = a?.level ?? defaultAchievementLevel;
    _dateAchieved = a == null ? null : DateTime.parse(a.dateAchieved);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _descriptionController.dispose();
    _certificateController.dispose();
    _dateController.dispose();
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
    final certificate = _certificateController.text.trim();
    final draft = Achievement(
      title: _titleController.text.trim(),
      issuer: _issuerController.text.trim(),
      description: _descriptionController.text.trim(),
      level: _level,
      dateAchieved: FormValidators.formatDate(_dateAchieved!),
      certificateUrl: certificate.isEmpty ? null : certificate,
    );

    setState(() => _isSubmitting = true);
    try {
      final saved = initial == null
          ? await api.createAchievement(draft, token: token)
          : await api.updateAchievement(initial.id!, draft, token: token);
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await showSummaryDialog(
        context: context,
        title: initial == null
            ? 'Achievement berhasil ditambahkan!'
            : 'Achievement berhasil diperbarui!',
        rows: {
          'Judul': saved.title,
          'Penyelenggara': saved.issuer,
          'Deskripsi': saved.description,
          'Level': saved.levelDisplay,
          'Tanggal': saved.dateAchieved,
          'Sertifikat': saved.certificateUrl ?? '-',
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
      title: widget.initial == null
          ? 'Add Achievement Form'
          : 'Edit Achievement',
      formKey: _formKey,
      onSave: _submit,
      isSubmitting: _isSubmitting,
      children: [
        paddedField(
          TextFormField(
            controller: _titleController,
            maxLength: _maxLength,
            decoration: formDecoration('Judul Pencapaian'),
            validator: (v) => FormValidators.requiredText(
              v,
              label: 'Judul',
              maxLength: _maxLength,
            ),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _issuerController,
            maxLength: _maxLength,
            decoration: formDecoration('Penyelenggara'),
            validator: (v) => FormValidators.requiredText(
              v,
              label: 'Penyelenggara',
              maxLength: _maxLength,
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
            decoration: formDecoration('Level'),
            initialValue: _level,
            items: achievementLevels.entries
                .map(
                  (l) => DropdownMenuItem(value: l.key, child: Text(l.value)),
                )
                .toList(),
            onChanged: (v) => setState(() => _level = v!),
          ),
        ),
        paddedField(
          DatePickerField(
            label: 'Tanggal Pencapaian',
            controller: _dateController,
            value: _dateAchieved,
            lastDate: DateTime.now(),
            onPicked: (date) {
              setState(() => _dateAchieved = date);
              _dateController.text = FormValidators.formatDate(date);
            },
            validator: (_) => FormValidators.pastOrTodayDate(_dateAchieved),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _certificateController,
            keyboardType: TextInputType.url,
            decoration: formDecoration(
              'URL Sertifikat',
              hint: 'https://... (opsional)',
            ),
            validator: FormValidators.optionalUrl,
          ),
        ),
      ],
    );
  }
}
