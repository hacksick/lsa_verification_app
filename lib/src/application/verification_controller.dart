import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/compliance_api.dart';
import '../domain/verification_models.dart';

class VerificationController extends ChangeNotifier {
  VerificationController({required this.api});
  final ComplianceApi api;
  VerificationState state = const VerificationState();
  Timer? _frictionTimer;
  bool frictionLogged = false;

  void beginConsentHesitation() {
    _frictionTimer?.cancel();
    frictionLogged = false;
    _frictionTimer = Timer(const Duration(seconds: 5), () {
      frictionLogged = true;
      debugPrint(
        '[UI_FRICTION_LOG] Timestamp: ${DateTime.now().toUtc().toIso8601String()} | Field: parent_consent_code | Hesitation Duration: 5.0s+',
      );
      notifyListeners();
    });
  }

  void resetHesitation() => _frictionTimer?.cancel();

  void resetVerification() {
    _frictionTimer?.cancel();
    frictionLogged = false;
    state = const VerificationState();
    notifyListeners();
  }

  Future<void> submit({
    required String predecessorId,
    required String lsaId,
    required String consentCode,
  }) async {
    if (state.submitLocked) return;
    resetHesitation();
    final predecessor = predecessorId.trim();
    if (predecessor.isEmpty) {
      state = state.copyWith(
        status: VerificationStatus.quarantined,
        message: 'Data Quarantined – Missing lineage.',
        submitLocked: false,
      );
      notifyListeners();
      return;
    }
    state = state.copyWith(
      status: VerificationStatus.processing,
      message: 'Checking compliance…',
    );
    notifyListeners();
    try {
      await api.verify(
        VerificationRequest(
          predecessorId: predecessor,
          lsaId: lsaId.trim(),
          parentConsentCode: consentCode.trim(),
          timestampUtc: DateTime.now().toUtc(),
        ),
      );
      state = state.copyWith(
        status: VerificationStatus.success,
        message: 'Verification successful. Data lineage confirmed.',
      );
    } catch (_) {
      state = state.copyWith(
        status: VerificationStatus.quarantined,
        message: 'Data Quarantined – Compliance Failure',
        submitLocked: true,
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _frictionTimer?.cancel();
    super.dispose();
  }
}
