import 'package:flutter_test/flutter_test.dart';
import 'package:lsa_verification_app/src/data/metadata_factory.dart';
import 'package:lsa_verification_app/src/domain/verification_models.dart';

void main() {
  test('metadata includes a UUID trace ID and SHA-256 logic hash', () {
    final headers = const MetadataFactory().headersFor(
      VerificationRequest(
        predecessorId: 'PRED-9982-XYZ',
        lsaId: 'LSA-7049',
        parentConsentCode: 'PCC-2026-9901',
        timestampUtc: DateTime.utc(2026, 8, 7, 11, 30),
      ),
    );

    expect(headers['Content-Type'], 'application/json');
    expect(headers['x-trace-id'], matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(headers['x-logic-hash'], matches(RegExp(r'^[0-9a-f]{64}$')));
  });
}
