import '../domain/verification_models.dart';

abstract interface class ComplianceApi {
  Future<void> verify(VerificationRequest request);
}
