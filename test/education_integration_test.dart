import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _educationPayload = {
  'institution': 'Universitas Indonesia',
  'degree': 'Sistem Informasi',
  'description': 'Program sarjana',
  'year_started': 2025,
  'year_ended': 2029,
  'is_current': false,
};

const _educationEntry = {
  ..._educationPayload,
  'id': 7,
  'star_count': 2,
  'is_starred': true,
};

void main() {
  test(
    'posts Education with the token and propagates an unauthorized response',
    () async {
      final client = ApiClient(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/education/');
          expect(jsonDecode(request.body), _educationPayload);
          final authorization = request.headers['Authorization'];
          if (authorization == 'Token revoked-token') {
            return http.Response('', 401);
          }
          expect(authorization, 'Token test-token');
          return http.Response(jsonEncode(_educationEntry), 201);
        }),
      );
      addTearDown(client.close);
      final education = Education.fromJson(_educationEntry);

      final saved = await client.createEducation(
        education,
        token: 'test-token',
      );
      expect(saved.id, 7);
      expect(saved.institution, 'Universitas Indonesia');
      await expectLater(
        client.createEducation(education, token: 'revoked-token'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            401,
          ),
        ),
      );
    },
  );

  testWidgets('opens the public list, retries, refreshes, and shows details', (
    tester,
  ) async {
    final initialResponse = Completer<http.Response>();
    var requestCount = 0;
    final client = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/education/');
        expect(request.headers['Authorization'], isNull);
        requestCount++;
        return switch (requestCount) {
          1 => initialResponse.future,
          2 => http.Response('[]', 200),
          _ => http.Response(jsonEncode([_educationEntry]), 200),
        };
      }),
    );

    await tester.pumpWidget(MyApp(apiClient: client));
    await tester.tap(find.text('Lihat Edukasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Daftar Edukasi'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    initialResponse.complete(http.Response('', 503));
    await tester.pumpAndSettle();
    expect(find.text('Daftar edukasi gagal dimuat.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada data edukasi.'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Universitas Indonesia'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Edukasi'), findsOneWidget);
    for (final value in [
      'Universitas Indonesia',
      'Sistem Informasi',
      'Program sarjana',
      '2025',
      '2029',
      'Tidak',
      '2',
      'Ya',
      '7',
    ]) {
      expect(find.text(value), findsOneWidget);
    }

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Lihat Edukasi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daftar Edukasi'), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(requestCount, 4);
  });
}
