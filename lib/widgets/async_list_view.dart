import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

/// Renders a [future] list with loading, error (with Retry), and empty
/// states, plus pull-to-refresh through [onRefresh].
class AsyncListView<T> extends StatelessWidget {
  const AsyncListView({
    required this.future,
    required this.onRefresh,
    required this.itemBuilder,
    this.emptyMessage = 'No data found.',
    super.key,
  });

  final Future<List<T>> future;
  final Future<void> Function() onRefresh;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;

  String _errorText(Object? error) => error is ApiException
      ? error.friendlyMessage
      : 'Cannot reach the server. Is the backend running?';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Failed to load: ${_errorText(snapshot.error)}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final items = snapshot.data ?? <T>[];
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Center(child: Text(emptyMessage)),
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            itemCount: items.length,
            itemBuilder: (context, index) => itemBuilder(context, items[index]),
          ),
        );
      },
    );
  }
}
