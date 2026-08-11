import 'package:flutter/material.dart';
import '../application/verification_controller.dart';
import '../data/compliance_api.dart';
import '../domain/verification_models.dart';

class LsaVerificationScreen extends StatefulWidget {
  const LsaVerificationScreen({super.key, required this.api});
  final ComplianceApi api;
  @override
  State<LsaVerificationScreen> createState() => _LsaVerificationScreenState();
}

class _LsaVerificationScreenState extends State<LsaVerificationScreen> {
  late final VerificationController controller;
  final lsaController = TextEditingController(text: 'LSA-7049');
  final consentController = TextEditingController();
  final predecessorController = TextEditingController(text: 'PRED-9982-XYZ');

  @override
  void initState() {
    super.initState();
    controller = VerificationController(api: widget.api);
  }

  @override
  void dispose() {
    controller.dispose();
    lsaController.dispose();
    consentController.dispose();
    predecessorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (_, __) => Scaffold(
      appBar: AppBar(
        title: const Text('LSA Onboarding Gate'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'HabotConnect Data Compliance',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 24),
            _StatusBanner(state: controller.state),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LSA profile verification',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Confirm the parent consent code before releasing this record.',
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: lsaController,
                      decoration: const InputDecoration(
                        labelText: 'LSA ID',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: predecessorController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Predecessor ID',
                        prefixIcon: Icon(Icons.account_tree_outlined),
                        helperText: 'Read-only lineage reference',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Focus(
                      onFocusChange: (focused) {
                        if (focused) {
                          controller.beginConsentHesitation();
                        } else {
                          controller.resetHesitation();
                        }
                      },
                      child: TextField(
                        controller: consentController,
                        onChanged: (_) => controller.beginConsentHesitation(),
                        decoration: const InputDecoration(
                          labelText: 'Parent consent code',
                          hintText: 'e.g. PCC-2026-9901',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed:
                  controller.state.submitLocked ||
                      controller.state.status == VerificationStatus.processing
                  ? null
                  : () => controller.submit(
                      predecessorId: predecessorController.text,
                      lsaId: lsaController.text,
                      consentCode: consentController.text,
                    ),
              icon: const Icon(Icons.lock_open),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Verify & Submit'),
              ),
            ),
            if (controller.frictionLogged)
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text(
                  'A hesitation event was recorded for this field.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.state});
  final VerificationState state;
  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = switch (state.status) {
      VerificationStatus.idle => (Colors.blue, Icons.info_outline, 'IDLE'),
      VerificationStatus.processing => (
        Colors.orange,
        Icons.sync,
        'PROCESSING',
      ),
      VerificationStatus.success => (
        Colors.green,
        Icons.check_circle_outline,
        'SUCCESS',
      ),
      VerificationStatus.quarantined => (
        Colors.red,
        Icons.gpp_bad_outlined,
        'QUARANTINED',
      ),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(state.message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
