import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/async_list_view.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// List screen shared by every portfolio section.
///
/// The future is created once in `initState` (never in `build`), so rebuilds
/// do not refetch. Opening an item or the add form reloads the list when
/// they report a change by popping with `true`.
class ResourceListScreen<T> extends StatefulWidget {
  const ResourceListScreen({
    required this.title,
    required this.load,
    required this.titleOf,
    required this.subtitleOf,
    required this.detailBuilder,
    required this.formBuilder,
    this.emptyMessage = 'No data found.',
    super.key,
  });

  final String title;
  final Future<List<T>> Function(ApiClient api) load;
  final String Function(T item) titleOf;
  final String Function(T item) subtitleOf;
  final Widget Function(T item) detailBuilder;
  final WidgetBuilder formBuilder;
  final String emptyMessage;

  @override
  State<ResourceListScreen<T>> createState() => _ResourceListScreenState<T>();
}

class _ResourceListScreenState<T> extends State<ResourceListScreen<T>> {
  late Future<List<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load(context.read<ApiClient>());
  }

  Future<void> _reload() async {
    final future = widget.load(context.read<ApiClient>());
    setState(() {
      _future = future;
    });
    try {
      await future;
    } on Exception {
      // AsyncListView renders the error state.
    }
  }

  Future<void> _open(T item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => widget.detailBuilder(item)),
    );
    if ((changed ?? false) && mounted) await _reload();
  }

  Future<void> _add() async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: widget.formBuilder),
    );
    if ((created ?? false) && mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        tooltip: 'Add',
        child: const Icon(Icons.add),
      ),
      body: AsyncListView<T>(
        future: _future,
        onRefresh: _reload,
        emptyMessage: widget.emptyMessage,
        itemBuilder: (context, item) => Card(
          child: ListTile(
            title: Text(widget.titleOf(item)),
            subtitle: Text(
              widget.subtitleOf(item),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(item),
          ),
        ),
      ),
    );
  }
}
