import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

import 'test_helpers.dart';

void main() {
  const projectJson = {
    'id': 'abc',
    'title': 'Portfolio',
    'description': 'Mobile app',
    'tech_stack': 'Flutter',
    'project_url': 'https://example.com',
  };

  test('getProjects parses the list and defaults the image to empty', () async {
    final api = fakeApiClient(
      (_) async => http.Response(jsonEncode([projectJson]), 200),
    );
    final projects = await api.getProjects();
    expect(projects.single.title, 'Portfolio');
    expect(projects.single.techStack, 'Flutter');
    expect(projects.single.projectImageUrl, '');
  });

  test('createProject sends the token and omits the id', () async {
    late http.Request sent;
    final api = fakeApiClient((request) async {
      sent = request;
      return http.Response(jsonEncode(projectJson), 201);
    });
    final created = await api.createProject(
      const Project(
        title: 'Portfolio',
        description: 'Mobile app',
        techStack: 'Flutter',
        projectUrl: 'https://example.com',
      ),
      token: 'tok',
    );
    expect(sent.headers['Authorization'], 'Token tok');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body.containsKey('id'), isFalse);
    expect(body['tech_stack'], 'Flutter');
    expect(created.id, 'abc');
  });

  test('obtainToken returns the token', () async {
    final api = fakeApiClient(
      (_) async => http.Response('{"token":"xyz"}', 200),
    );
    expect(await api.obtainToken('u', 'p'), 'xyz');
  });

  test('non-2xx responses throw ApiException', () async {
    final api = fakeApiClient((_) async => http.Response('nope', 401));
    expect(
      api.getProjects(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });

  group('AuthState', () {
    test('login stores the token and logout clears it', () async {
      final api = fakeApiClient((request) async {
        if (request.url.path.endsWith('/auth/token/')) {
          return http.Response('{"token":"xyz"}', 200);
        }
        return http.Response('', 204);
      });
      final auth = AuthState(api);
      await auth.login('u', 'p');
      expect(auth.isLoggedIn, isTrue);
      await auth.logout();
      expect(auth.isLoggedIn, isFalse);
    });

    test('logout clears the token even when the server rejects it', () async {
      final api = fakeApiClient((_) async => http.Response('invalid', 401));
      final auth = AuthState(api, initialToken: 'stale');
      await auth.logout();
      expect(auth.token, isNull);
    });
  });

  group('experiences and achievements', () {
    test('getExperiences parses server computed fields', () async {
      final api = fakeApiClient(
        (_) async => http.Response(jsonEncode([experienceJson]), 200),
      );
      final item = (await api.getExperiences()).single;
      expect(item.categoryDisplay, 'Part-Time');
      expect(item.starCount, 2);
      expect(item.endedAt, isNull);
    });

    test(
      'createExperience omits read-only fields and sends the token',
      () async {
        late http.Request sent;
        final api = fakeApiClient((request) async {
          sent = request;
          return http.Response(jsonEncode(experienceJson), 201);
        });
        await api.createExperience(
          Experience.fromJson(experienceJson),
          token: 'tok',
        );
        final body = jsonDecode(sent.body) as Map<String, dynamic>;
        expect(sent.method, 'POST');
        expect(sent.headers['Authorization'], 'Token tok');
        expect(body.keys, containsAll(['title', 'started_at', 'ended_at']));
        expect(
          body.keys,
          isNot(
            anyOf(
              contains('id'),
              contains('star_count'),
              contains('is_ongoing'),
            ),
          ),
        );
      },
    );

    test('updateExperience PATCHes and deleteExperience DELETEs', () async {
      final methods = <String>[];
      final api = fakeApiClient((request) async {
        methods.add('${request.method} ${request.url.path}');
        return request.method == 'DELETE'
            ? http.Response('', 204)
            : http.Response(jsonEncode(experienceJson), 200);
      });
      await api.updateExperience(
        'e1',
        Experience.fromJson(experienceJson),
        token: 'tok',
      );
      await api.deleteExperience('e1', token: 'tok');
      expect(methods, [
        'PATCH /api/v1/experiences/e1/',
        'DELETE /api/v1/experiences/e1/',
      ]);
    });

    test('achievements round trip through the API', () async {
      final api = fakeApiClient(
        (r) async => r.method == 'DELETE'
            ? http.Response('', 204)
            : http.Response(jsonEncode([achievementJson]), 200),
      );
      expect((await api.getAchievements()).single.levelDisplay, 'National');
      await api.deleteAchievement('a1', token: 'tok');
    });
  });

  group('ApiException', () {
    test('friendlyMessage never exposes the raw body', () {
      const error = ApiException(500, '<html>stack trace</html>');
      expect(error.friendlyMessage, isNot(contains('stack')));
    });

    test('400 lists the field errors', () {
      const error = ApiException(400, '{"title":["Title cannot be empty."]}');
      expect(error.friendlyMessage, contains('title: Title cannot be empty.'));
    });
  });
}
