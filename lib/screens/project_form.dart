import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/form_validators.dart';
import 'package:myportofolio_mobile/widgets/api_error_handler.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/form_page_scaffold.dart';
import 'package:myportofolio_mobile/widgets/form_styles.dart';
import 'package:myportofolio_mobile/widgets/summary_dialog.dart';
import 'package:provider/provider.dart';

/// Form to create (or edit, when [initial] is given) a Project through the
/// authenticated API. Fields mirror the backend `ProjectSerializer`.
class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({this.initial, super.key});

  /// Project being edited; null means create mode.
  final Project? initial;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  static const int _titleMaxLength = 100;
  static const int _techMaxLength = 200;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _techController;
  late final TextEditingController _urlController;
  late final TextEditingController _imageController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _titleController = TextEditingController(text: p?.title);
    _descriptionController = TextEditingController(text: p?.description);
    _techController = TextEditingController(text: p?.techStack);
    _urlController = TextEditingController(text: p?.projectUrl);
    _imageController = TextEditingController(text: p?.projectImageUrl);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _techController.dispose();
    _urlController.dispose();
    _imageController.dispose();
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
    final draft = Project(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      techStack: _techController.text.trim(),
      projectUrl: _urlController.text.trim(),
      projectImageUrl: _imageController.text.trim(),
    );

    setState(() => _isSubmitting = true);
    try {
      final saved = initial == null
          ? await api.createProject(draft, token: token)
          : await api.updateProject(initial.id!, draft, token: token);
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await showSummaryDialog(
        context: context,
        title: initial == null
            ? 'Proyek berhasil ditambahkan!'
            : 'Proyek berhasil diperbarui!',
        rows: {
          'Judul': saved.title,
          'Deskripsi': saved.description,
          'Tech stack': saved.techStack,
          'URL': saved.projectUrl,
          'Gambar': saved.projectImageUrl.isEmpty ? '-' : saved.projectImageUrl,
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
      title: widget.initial == null ? 'Add Project Form' : 'Edit Project',
      formKey: _formKey,
      onSave: _submit,
      isSubmitting: _isSubmitting,
      children: [
        paddedField(
          TextFormField(
            controller: _titleController,
            maxLength: _titleMaxLength,
            decoration: formDecoration('Title'),
            validator: (v) => FormValidators.requiredText(
              v,
              label: 'Title',
              maxLength: _titleMaxLength,
            ),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _descriptionController,
            maxLines: 5,
            decoration: formDecoration('Description'),
            validator: (v) =>
                FormValidators.requiredText(v, label: 'Description'),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _techController,
            maxLength: _techMaxLength,
            decoration: formDecoration(
              'Tech Stack',
              hint: 'e.g. Flutter, Django, Figma',
            ),
            validator: (v) => FormValidators.requiredText(
              v,
              label: 'Tech stack',
              maxLength: _techMaxLength,
            ),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: formDecoration('Project URL', hint: 'https://...'),
            validator: (v) =>
                FormValidators.requiredText(v, label: 'Project URL') ??
                FormValidators.optionalUrl(v),
          ),
        ),
        paddedField(
          TextFormField(
            controller: _imageController,
            keyboardType: TextInputType.url,
            decoration: formDecoration(
              'Project Image URL (Optional)',
              hint: 'https://... (optional)',
            ),
            validator: FormValidators.optionalUrl,
          ),
        ),
      ],
    );
  }
}
