import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lsa_verification_app/src/data/http_compliance_api.dart';
import 'package:lsa_verification_app/src/domain/verification_models.dart';

final _request = VerificationRequest(
  predecessorId: 'PRED-9982-XYZ',
  lsaId: 'LSA-7049',
  parentConsentCode: 'PCC-2026-9901',
  timestampUtc: DateTime(2026, 8, 7, 11, 30),
);

void main() {
  test(
    'maps the request to the required POST endpoint, body, and headers',
    () async {
      final api = HttpComplianceApi(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(
            request.url.toString(),
            'https://api.habotconnect.com/v1/compliance/verify',
          );
          expect(request.headers['content-type'], 'application/json');
          expect(
            request.headers['x-trace-id'],
            matches(RegExp(r'^[0-9a-f-]{36}$')),
          );
          expect(
            request.headers['x-logic-hash'],
            matches(RegExp(r'^[0-9a-f]{64}$')),
          );
          expect(jsonDecode(request.body), _request.toJson());
          return http.Response('{"status":"ok"}', 200);
        }),
      );

      await api.verify(_request);
    },
  );

  test('treats a null API status as a fail-closed compliance error', () async {
    final api = HttpComplianceApi(
      client: MockClient((_) async => http.Response('{"status":null}', 200)),
    );

    expect(api.verify(_request), throwsA(isA<ComplianceException>()));
  });
}
