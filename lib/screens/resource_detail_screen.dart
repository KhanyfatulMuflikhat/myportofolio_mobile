import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/api_error_handler.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Detail screen shared by every portfolio section.
///
/// Shows every entry of [fields] (and the image when [imageUrl] is not
/// empty). Edit and Delete only appear while logged in. The screen pops with
/// `true` after a change so the list can refresh.
class ResourceDetailScreen extends StatelessWidget {
  const ResourceDetailScreen({
    required this.title,
    required this.fields,
    required this.onDelete,
    required this.editBuilder,
    this.imageUrl,
    super.key,
  });

  final String title;
  final Map<String, String> fields;
  final String? imageUrl;
  final Future<void> Function(ApiClient api, String token) onDelete;
  final WidgetBuilder editBuilder;

  Future<void> _edit(BuildContext context) async {
    if (!await ensureLoggedIn(context)) return;
    if (!context.mounted) return;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: editBuilder),
    );
    if ((changed ?? false) && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final api = context.read<ApiClient>();
    final token = context.read<AuthState>().token;
    if (token == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await onDelete(api, token);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Deleted.')));
      navigator.pop(true);
    } on Exception catch (e) {
      if (!context.mounted) return;
      await handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final image = imageUrl ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (isLoggedIn) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit',
              onPressed: () => _edit(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Delete',
              onPressed: () => _delete(context),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (image.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    image,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(
                          height: 120,
                          child: Center(
                            child: Icon(Icons.broken_image, size: 40),
                          ),
                        ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              for (final entry in fields.entries) ...[
                Text(entry.key, style: theme.textTheme.labelLarge),
                SelectableText(entry.value),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
