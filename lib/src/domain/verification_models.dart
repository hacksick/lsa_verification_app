enum VerificationStatus { idle, processing, quarantined, success }

class VerificationRequest {
  const VerificationRequest({
    required this.predecessorId,
    required this.lsaId,
    required this.parentConsentCode,
    required this.timestampUtc,
  });
  final String predecessorId;
  final String lsaId;
  final String parentConsentCode;
  final DateTime timestampUtc;

  Map<String, Object> toJson() => {
    'predecessor_id': predecessorId,
    'lsa_id': lsaId,
    'parent_consent_code': parentConsentCode,
    'timestamp_utc': timestampUtc.toUtc().toIso8601String(),
  };
}

class VerificationState {
  const VerificationState({
    this.status = VerificationStatus.idle,
    this.message = 'Ready for compliance verification.',
    this.submitLocked = false,
  });
  final VerificationStatus status;
  final String message;
  final bool submitLocked;
  VerificationState copyWith({
    VerificationStatus? status,
    String? message,
    bool? submitLocked,
  }) => VerificationState(
    status: status ?? this.status,
    message: message ?? this.message,
    submitLocked: submitLocked ?? this.submitLocked,
  );
}

class LineageException implements Exception {
  const LineageException();
  @override
  String toString() => 'A valid predecessor_id is required before submission.';
}

class ComplianceException implements Exception {
  const ComplianceException(this.reason);
  final String reason;
  @override
  String toString() => reason;
}
