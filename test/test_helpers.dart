import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// ApiClient backed by a fake HTTP handler, so tests never touch the network.
ApiClient fakeApiClient([
  Future<http.Response> Function(http.Request)? handler,
]) {
  return ApiClient(
    client: MockClient(handler ?? (_) async => http.Response('[]', 200)),
    baseUrl: 'http://test',
  );
}

/// The real app wired to a fake API client.
Widget testMyApp([ApiClient? client]) =>
    MyApp(apiClient: client ?? fakeApiClient());

/// Wraps [home] with the same providers as the app.
/// Pass [token] to start logged in.
Widget testApp(Widget home, {ApiClient? client, String? token}) {
  final api = client ?? fakeApiClient();
  return MultiProvider(
    providers: [
      Provider.value(value: api),
      ChangeNotifierProvider(
        create: (_) => AuthState(api, initialToken: token),
      ),
    ],
    child: MaterialApp(home: home),
  );
}

/// Sample payloads shaped like the DRF serializers.
final experienceJson = <String, dynamic>{
  'id': 'e1',
  'title': 'Asisten Dosen',
  'description': 'Membantu kelas',
  'category': 'part-time',
  'category_display': 'Part-Time',
  'thumbnail': null,
  'started_at': '2025-01-01',
  'ended_at': null,
  'is_ongoing': true,
  'star_count': 2,
  'is_starred': false,
  'starred_by_names': 'a, b',
};

final achievementJson = <String, dynamic>{
  'id': 'a1',
  'title': 'Juara 1',
  'issuer': 'Fasilkom',
  'description': 'Lomba web',
  'level': 'national',
  'level_display': 'National',
  'date_achieved': '2025-01-01',
  'certificate_url': null,
  'star_count': 0,
  'is_starred': false,
  'starred_by_names': '',
};
