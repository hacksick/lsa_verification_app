import 'package:flutter_test/flutter_test.dart';
import 'package:lsa_verification_app/src/application/verification_controller.dart';
import 'package:lsa_verification_app/src/data/compliance_api.dart';
import 'package:lsa_verification_app/src/domain/verification_models.dart';

class RecordingApi implements ComplianceApi {
  int calls = 0;
  @override
  Future<void> verify(VerificationRequest request) async {
    calls++;
  }
}

class FailingApi implements ComplianceApi {
  @override
  Future<void> verify(VerificationRequest request) async {
    throw const ComplianceException('Data Quarantined – Compliance Failure');
  }
}

void main() {
  test('missing lineage is quarantined without a network call', () async {
    final api = RecordingApi();
    final controller = VerificationController(api: api);
    await controller.submit(
      predecessorId: '',
      lsaId: 'LSA-7049',
      consentCode: 'PCC-2026-9901',
    );
    expect(api.calls, 0);
    expect(controller.state.status, VerificationStatus.quarantined);
    controller.dispose();
  });

  test('valid submission reaches success', () async {
    final controller = VerificationController(api: RecordingApi());
    await controller.submit(
      predecessorId: 'PRED-9982-XYZ',
      lsaId: 'LSA-7049',
      consentCode: 'PCC-2026-9901',
    );
    expect(controller.state.status, VerificationStatus.success);
    controller.dispose();
  });

  test('API failure locks the submission and quarantines data', () async {
    final controller = VerificationController(api: FailingApi());
    await controller.submit(
      predecessorId: 'PRED-9982-XYZ',
      lsaId: 'LSA-7049',
      consentCode: 'PCC-2026-9901',
    );
    expect(controller.state.status, VerificationStatus.quarantined);
    expect(controller.state.submitLocked, isTrue);
    controller.dispose();
  });
}
