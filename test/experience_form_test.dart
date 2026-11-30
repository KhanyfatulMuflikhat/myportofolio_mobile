import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('create: picks a date, POSTs with the token, shows a dialog', (
    tester,
  ) async {
    late http.Request sent;
    final api = fakeApiClient((request) async {
      sent = request;
      return http.Response(jsonEncode(experienceJson), 201);
    });
    await tester.pumpWidget(
      testApp(const ExperienceFormPage(), client: api, token: 'tok'),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Asisten Dosen');
    await tester.enterText(find.byType(TextFormField).at(1), 'Membantu kelas');
    await tester.ensureVisible(find.text('Masih berlangsung'));
    await tester.tap(find.text('Masih berlangsung'));
    await tester.pump();

    final startField = find.widgetWithText(TextFormField, 'Tanggal Mulai');
    await tester.ensureVisible(startField);
    await tester.pumpAndSettle();
    await tester.tap(startField);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextButton).last,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(sent.method, 'POST');
    expect(sent.headers['Authorization'], 'Token tok');
    expect(find.text('Experience berhasil ditambahkan!'), findsOneWidget);
    expect(find.text('Judul: Asisten Dosen'), findsOneWidget);
  });

  testWidgets('edit: prefilled form sends PATCH to the item URL', (
    tester,
  ) async {
    late http.Request sent;
    final api = fakeApiClient((request) async {
      sent = request;
      return http.Response(jsonEncode(experienceJson), 200);
    });
    await tester.pumpWidget(
      testApp(
        ExperienceFormPage(initial: Experience.fromJson(experienceJson)),
        client: api,
        token: 'tok',
      ),
    );
    expect(find.text('Asisten Dosen'), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(sent.method, 'PATCH');
    expect(sent.url.path, '/api/v1/experiences/e1/');
    expect(find.text('Experience berhasil diperbarui!'), findsOneWidget);
  });

  testWidgets('a 401 clears the session and asks to log in again', (
    tester,
  ) async {
    final api = fakeApiClient((_) async => http.Response('nope', 401));
    await tester.pumpWidget(
      testApp(
        ExperienceFormPage(initial: Experience.fromJson(experienceJson)),
        client: api,
        token: 'stale',
      ),
    );
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Session expired. Please log in again.'), findsOneWidget);
  });
}
