import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

const _educationPath = '/api/v1/education/';
const _loginPath = '/api/v1/auth/token/';
const _education = {
  'institution': 'Universitas Indonesia',
  'degree': 'Sistem Informasi',
  'description': 'Program sarjana',
  'year_started': 2025,
};

void main() {
  testWidgets('requires login before opening from home and the drawer', (
    tester,
  ) async {
    final apiClient = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, _loginPath);
        return http.Response('{"token":"test-token"}', 200);
      }),
    );
    await tester.pumpWidget(MyApp(apiClient: apiClient));

    await _tap(tester, find.text('Tambah Edukasi'));
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(EducationFormPage), findsNothing);

    final drawer = find.byTooltip('Open navigation menu');
    await _tap(tester, drawer);
    await _tap(tester, find.text('Add Education'));
    await _login(tester);
    expect(find.byType(EducationFormPage), findsOneWidget);

    await _tap(tester, drawer);
    await _tap(tester, find.text('Home'));
    expect(find.text('MyPortfolio'), findsOneWidget);
  });

  testWidgets('validates input and opens the list with the saved education', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);

    final saved = {
      ..._education,
      'id': 7,
      'year_ended': null,
      'is_current': true,
    };
    final saveResponse = Completer<http.Response>();
    final educationRequests = <String>[];
    final apiClient = ApiClient(
      client: MockClient((request) async {
        switch ((request.method, request.url.path)) {
          case ('POST', _loginPath):
            return http.Response('{"token":"test-token"}', 200);
          case ('POST', _educationPath):
            educationRequests.add(request.method);
            expect(request.headers['Authorization'], 'Token test-token');
            expect(jsonDecode(request.body), {
              ..._education,
              'year_ended': null,
              'is_current': true,
            });
            return saveResponse.future;
          case ('GET', _educationPath):
            educationRequests.add(request.method);
            expect(request.headers['Authorization'], isNull);
            return http.Response(jsonEncode([saved]), 200);
          default:
            throw StateError('Unexpected request ${request.url}');
        }
      }),
    );
    await tester.pumpWidget(MyApp(apiClient: apiClient));
    await _tap(tester, find.text('Tambah Edukasi'));
    await _login(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    await _fill(tester, 'Nama Sekolah / Universitas', '   ');
    await _fill(
      tester,
      'Jenjang / Program Studi',
      List.filled(256, 'a').join(),
    );
    await _fill(tester, 'Deskripsi', 'Program sarjana');
    await _fill(tester, 'Tahun Masuk', '2025');
    await _fill(tester, 'Tahun Selesai', '2024');
    await _tap(tester, find.widgetWithText(FilledButton, 'Simpan'));

    expect(find.text('Kolom ini wajib diisi.'), findsOneWidget);
    expect(find.text('Maksimal 255 karakter.'), findsOneWidget);
    expect(
      find.text('Tahun selesai tidak boleh sebelum tahun masuk.'),
      findsOneWidget,
    );
    expect(educationRequests, isEmpty);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await _fill(
      tester,
      'Nama Sekolah / Universitas',
      ' Universitas Indonesia ',
    );
    await _fill(tester, 'Jenjang / Program Studi', 'Sistem Informasi');
    await _tap(tester, find.byType(SwitchListTile));
    expect(find.widgetWithText(TextFormField, 'Tahun Selesai'), findsNothing);
    await _tap(tester, find.widgetWithText(FilledButton, 'Simpan'));

    final saving = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Menyimpan…'),
    );
    expect(saving.onPressed, isNull);
    expect(educationRequests, ['POST']);

    saveResponse.complete(http.Response(jsonEncode(saved), 201));
    await tester.pumpAndSettle();
    expect(find.text('Edukasi berhasil ditambahkan.'), findsOneWidget);
    expect(find.text('Daftar Edukasi'), findsOneWidget);
    expect(
      find.widgetWithText(ListTile, 'Universitas Indonesia'),
      findsOneWidget,
    );
    expect(educationRequests, ['POST', 'GET']);
  });

  testWidgets('shows API errors and keeps input when the session expires', (
    tester,
  ) async {
    var logins = 0;
    final submittedTokens = <String?>[];
    final payload = {..._education, 'year_ended': 2029, 'is_current': false};
    final saved = {...payload, 'id': 7};
    final apiClient = ApiClient(
      client: MockClient((request) async {
        switch ((request.method, request.url.path)) {
          case ('POST', _loginPath):
            logins++;
            final token = logins == 1 ? 'old-token' : 'new-token';
            return http.Response(jsonEncode({'token': token}), 200);
          case ('POST', _educationPath):
            expect(jsonDecode(request.body), payload);
            submittedTokens.add(request.headers['Authorization']);
            return switch (submittedTokens.length) {
              1 => http.Response('', 403),
              2 => http.Response('', 401),
              _ => http.Response(jsonEncode(saved), 201),
            };
          case ('GET', _educationPath):
            return http.Response(jsonEncode([saved]), 200);
          default:
            throw StateError('Unexpected request ${request.url}');
        }
      }),
    );
    await tester.pumpWidget(MyApp(apiClient: apiClient));
    await _tap(tester, find.text('Tambah Edukasi'));
    await _login(tester);
    final auth = tester
        .element(find.byType(EducationFormPage))
        .read<AuthState>();

    await _fill(tester, 'Nama Sekolah / Universitas', 'Universitas Indonesia');
    await _fill(tester, 'Jenjang / Program Studi', 'Sistem Informasi');
    await _fill(tester, 'Deskripsi', 'Program sarjana');
    await _fill(tester, 'Tahun Masuk', '2025');
    await _fill(tester, 'Tahun Selesai', '2029');
    final save = find.widgetWithText(FilledButton, 'Simpan');
    await _tap(tester, save);

    expect(
      find.text('Hanya pemilik portofolio yang dapat menambahkan edukasi.'),
      findsOneWidget,
    );
    expect(auth.token, 'old-token');
    expect(find.byType(EducationFormPage), findsOneWidget);

    await _dismissMessage(tester);
    await _tap(tester, save);
    expect(
      find.text('Sesi berakhir. Login ulang untuk menyimpan edukasi.'),
      findsOneWidget,
    );
    expect(auth.token, isNull);
    await _dismissMessage(tester);
    await _login(tester);
    expect(find.byType(EducationFormPage), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(submittedTokens, ['Token old-token', 'Token old-token']);

    await _tap(tester, save);
    expect(submittedTokens, [
      'Token old-token',
      'Token old-token',
      'Token new-token',
    ]);
    expect(find.text('Daftar Edukasi'), findsOneWidget);
    expect(
      find.widgetWithText(ListTile, 'Universitas Indonesia'),
      findsOneWidget,
    );
  });
}

Future<void> _dismissMessage(WidgetTester tester) async {
  await _tap(
    tester,
    find.descendant(
      of: find.byType(SnackBar),
      matching: find.byType(IconButton),
    ),
  );
}

Future<void> _login(WidgetTester tester) async {
  expect(find.byType(LoginScreen), findsOneWidget);
  await _fill(tester, 'Username', 'owner');
  await _fill(tester, 'Password', 'test-password');
  await _tap(tester, find.widgetWithText(FilledButton, 'Login'));
}

Future<void> _fill(WidgetTester tester, String label, String value) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
