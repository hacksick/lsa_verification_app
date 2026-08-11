import '../domain/verification_models.dart';
import 'compliance_api.dart';

class FakeComplianceApi implements ComplianceApi {
  @override
  Future<void> verify(VerificationRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (request.parentConsentCode.trim() == 'TIMEOUT') {
      throw const ComplianceException('Data Quarantined – Compliance Failure');
    }
    // The valid demo code represents the mock endpoint's successful response.
    if (request.parentConsentCode.trim() != 'PCC-2026-9901') {
      throw const ComplianceException('Data Quarantined – Compliance Failure');
    }
  }
}
