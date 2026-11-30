import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Shows a friendly SnackBar for [error].
///
/// On HTTP 401 the stored session is cleared and the login screen opens.
/// Returns true only if the user logged in again.
Future<bool> handleApiError(BuildContext context, Object error) async {
  final messenger = ScaffoldMessenger.of(context);
  final auth = context.read<AuthState>();

  void show(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  if (error is ApiException) {
    if (error.statusCode == 401) {
      await auth.logout();
      show('Session expired. Please log in again.');
      if (!context.mounted) return false;
      return await ensureLoggedIn(context);
    }
    show(error.friendlyMessage);
    return false;
  }
  show('Cannot reach the server. Is the backend running?');
  return false;
}
