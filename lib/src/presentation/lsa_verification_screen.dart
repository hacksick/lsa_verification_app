import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/verification_controller.dart';
import '../data/compliance_api.dart';
import '../domain/verification_models.dart';

const _ink = Color(0xFF151515);
const _muted = Color(0xFF8A8A8A);
const _line = Color(0xFFE7E7E7);
const _field = Color(0xFFF7F7F7);
const _brand = Color(0xFF151515);

enum _DemoScenario { valid, missingLineage, apiFailure }

/// Stateless screen entry point. Stateful text/input orchestration lives in
/// [LsaVerificationFlow], outside the presentation component boundary.
class LsaVerificationScreen extends StatelessWidget {
  const LsaVerificationScreen({super.key, required this.api});

  final ComplianceApi api;

  @override
  Widget build(BuildContext context) => LsaVerificationFlow(api: api);
}

class LsaVerificationFlow extends StatefulWidget {
  const LsaVerificationFlow({super.key, required this.api});

  final ComplianceApi api;

  @override
  State<LsaVerificationFlow> createState() => _LsaVerificationFlowState();
}

class _LsaVerificationFlowState extends State<LsaVerificationFlow> {
  late final VerificationController controller;
  final lsaController = TextEditingController(text: 'LSA-7049');
  final consentController = TextEditingController();
  final predecessorController = TextEditingController(text: 'PRED-9982-XYZ');
  bool attemptedSubmit = false;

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

  void dismissKeyboard() {
    // Deferring prevents iOS from losing its active text-input connection while
    // it is still constructing the native selection/context menu for the tap.
    final focusedField = FocusManager.instance.primaryFocus;
    if (focusedField == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && FocusManager.instance.primaryFocus == focusedField) {
        focusedField.unfocus();
      }
    });
  }

  Future<void> submit() async {
    dismissKeyboard();
    setState(() => attemptedSubmit = true);
    if (consentController.text.trim().isEmpty) return;
    await controller.submit(
      predecessorId: predecessorController.text,
      lsaId: lsaController.text,
      consentCode: consentController.text,
    );
    if (controller.state.submitLocked) consentController.clear();
    if (mounted && controller.state.status == VerificationStatus.success) {
      await _showVerifiedSheet();
    }
  }

  Future<void> _showVerifiedSheet() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) =>
        _VerifiedSheet(onDone: () => Navigator.of(sheetContext).pop()),
  );

  void resetDemo() {
    dismissKeyboard();
    consentController.clear();
    setState(() => attemptedSubmit = false);
    controller.resetVerification();
  }

  Future<void> _showDemoScenarios() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Demo test cases',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'These controls are only available in debug builds.',
              style: TextStyle(color: _muted),
            ),
            const SizedBox(height: 12),
            _DemoTile(
              icon: Icons.check_circle_outline,
              title: 'Valid submission',
              subtitle: 'Uses PCC-2026-9901 and valid lineage',
              onTap: () => _loadScenario(sheetContext, _DemoScenario.valid),
            ),
            _DemoTile(
              icon: Icons.account_tree_outlined,
              title: 'Missing lineage',
              subtitle: 'Blocks the network call before submission',
              onTap: () =>
                  _loadScenario(sheetContext, _DemoScenario.missingLineage),
            ),
            _DemoTile(
              icon: Icons.error_outline,
              title: 'Fail-closed API error',
              subtitle: 'Simulates a timeout/compliance failure',
              onTap: () =>
                  _loadScenario(sheetContext, _DemoScenario.apiFailure),
            ),
          ],
        ),
      ),
    ),
  );

  void _loadScenario(BuildContext sheetContext, _DemoScenario scenario) {
    Navigator.of(sheetContext).pop();
    dismissKeyboard();
    controller.resetVerification();
    setState(() {
      attemptedSubmit = false;
      lsaController.text = 'LSA-7049';
      predecessorController.text = scenario == _DemoScenario.missingLineage
          ? ''
          : 'PRED-9982-XYZ';
      consentController.text = switch (scenario) {
        _DemoScenario.valid => 'PCC-2026-9901',
        _DemoScenario.missingLineage => 'PCC-2026-9901',
        _DemoScenario.apiFailure => 'TIMEOUT',
      };
    });
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Scaffold(
        backgroundColor: const Color(0xFFFFFEFC),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: dismissKeyboard,
          child: SafeArea(
            bottom: false,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const _ProductHeader(),
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.sizeOf(context).height - 176,
                  ),
                  padding: EdgeInsets.fromLTRB(
                    24,
                    28,
                    24,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  decoration: const BoxDecoration(color: Color(0xFFFFFEFC)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionHeading(),
                      const SizedBox(height: 22),
                      _SystemStatusBanner(state: controller.state),
                      const SizedBox(height: 22),
                      const _FieldLabel(
                        label: 'LSA identifier',
                        caption: 'Assigned profile record',
                      ),
                      const SizedBox(height: 8),
                      _Input(
                        controller: lsaController,
                        icon: Icons.badge_outlined,
                        action: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      const _FieldLabel(
                        label: 'Lineage reference',
                        caption: 'System generated · Read only',
                      ),
                      const SizedBox(height: 8),
                      _Input(
                        controller: predecessorController,
                        icon: Icons.account_tree_outlined,
                        readOnly: true,
                        trailing: Icons.lock_outline,
                      ),
                      const SizedBox(height: 20),
                      const _FieldLabel(
                        label: 'Parent consent code',
                        caption: 'Required to complete verification',
                      ),
                      const SizedBox(height: 8),
                      Focus(
                        onFocusChange: (focused) {
                          if (focused) {
                            controller.beginConsentHesitation();
                          } else {
                            controller.resetHesitation();
                          }
                        },
                        child: _Input(
                          controller: consentController,
                          icon: Icons.key_outlined,
                          hint: 'PCC-2026-9901',
                          capitalization: TextCapitalization.characters,
                          action: TextInputAction.done,
                          error:
                              attemptedSubmit &&
                                  consentController.text.trim().isEmpty
                              ? 'Enter a valid consent code'
                              : null,
                          onChanged: (_) {
                            controller.beginConsentHesitation();
                            if (attemptedSubmit) setState(() {});
                          },
                          onSubmitted: (_) => dismissKeyboard(),
                        ),
                      ),
                      if (controller.frictionLogged) const _FrictionEvent(),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton(
                          onPressed:
                              controller.state.submitLocked ||
                                  controller.state.status ==
                                      VerificationStatus.processing
                              ? null
                              : submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: _ink,
                            disabledBackgroundColor: const Color(0xFFE4E9EF),
                            disabledForegroundColor: _muted,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child:
                              controller.state.status ==
                                  VerificationStatus.processing
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text('Verifying…'),
                                  ],
                                )
                              : const Text(
                                  'Verify & Submit',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      if (controller.state.submitLocked)
                        Center(
                          child: TextButton(
                            onPressed: resetDemo,
                            child: const Text('Reset verification'),
                          ),
                        ),
                      const SizedBox(height: 18),
                      const _PrivacyNote(),
                      if (kDebugMode) ...[
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton.icon(
                            onPressed: _showDemoScenarios,
                            icon: const Icon(Icons.science_outlined, size: 16),
                            label: const Text('Demo test cases'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(24, 20, 24, 26),
    child: Row(
      children: [
        const _BrandMark(),
        const Spacer(),
        const CircleAvatar(
          radius: 15,
          backgroundColor: Color(0xFFDCEBFF),
          child: Icon(Icons.person_outline_rounded, color: Color(0xFF2878D4)),
        ),
      ],
    ),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/logo/habot_logo.png',
    width: 124,
    height: 42,
    fit: BoxFit.contain,
    alignment: Alignment.centerLeft,
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'LSA Onboarding Gate',
        style: TextStyle(
          color: _ink,
          fontSize: 27,
          height: 1.1,
          fontWeight: FontWeight.w700,
          letterSpacing: -.5,
        ),
      ),
      SizedBox(height: 8),
      Text(
        'HabotConnect Data Compliance',
        style: TextStyle(color: _muted, fontSize: 15, height: 1.45),
      ),
    ],
  );
}

class _SystemStatusBanner extends StatelessWidget {
  const _SystemStatusBanner({required this.state});

  final VerificationState state;

  @override
  Widget build(BuildContext context) {
    final (color, icon, title, detail) = switch (state.status) {
      VerificationStatus.idle => (
        const Color(0xFF2878D4),
        Icons.circle_outlined,
        'Idle',
        'Ready for a compliance submission',
      ),
      VerificationStatus.processing => (
        const Color(0xFFC47F00),
        Icons.sync_rounded,
        'Processing',
        'Checking consent and data lineage',
      ),
      VerificationStatus.quarantined => (
        const Color(0xFFC43D3D),
        Icons.gpp_bad_outlined,
        'Quarantined (Fail-Closed)',
        state.message,
      ),
      VerificationStatus.success => (
        _ink,
        Icons.check_circle_outline,
        'Success',
        'Verification complete',
      ),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'System: $title',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: _ink),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.caption});

  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        label,
        style: const TextStyle(
          color: _ink,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      const Spacer(),
      Text(caption, style: const TextStyle(color: _muted, fontSize: 11.5)),
    ],
  );
}

class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    required this.icon,
    this.hint,
    this.readOnly = false,
    this.trailing,
    this.error,
    this.action,
    this.capitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final IconData icon;
  final String? hint;
  final bool readOnly;
  final IconData? trailing;
  final String? error;
  final TextInputAction? action;
  final TextCapitalization capitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (_, value, __) => TextField(
          controller: controller,
          readOnly: readOnly,
          textInputAction: action,
          textCapitalization: capitalization,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: const TextStyle(color: _ink, fontSize: 15.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFB0B0B0),
              fontSize: 15.5,
              fontWeight: FontWeight.w400,
            ),
            errorText: error,
            prefixIcon: Icon(icon, size: 21, color: _muted),
            suffixIcon: !readOnly && value.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear field',
                    icon: const Icon(Icons.close_rounded, size: 19),
                    color: _muted,
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                  )
                : trailing == null
                ? null
                : Icon(trailing, size: 18, color: _muted),
            filled: true,
            fillColor: _field,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _brand, width: 1.5),
            ),
          ),
        ),
      );
}

class _VerifiedSheet extends StatelessWidget {
  const _VerifiedSheet({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E2E2),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
              'assets/logo/habot_logo.png',
              width: 102,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              color: Color(0xFFF0F0F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: _ink, size: 40),
          ),
          const SizedBox(height: 18),
          const Text(
            'Verification complete',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _ink,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -.45,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'The LSA profile, parent consent, and data lineage have been verified.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: onDone,
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _FrictionEvent extends StatelessWidget {
  const _FrictionEvent();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 10),
    child: Row(
      children: [
        Icon(Icons.schedule, size: 15, color: _muted),
        SizedBox(width: 6),
        Text(
          'Hesitation event recorded at 5 seconds',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
      ],
    ),
  );
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) => const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.lock_outline, size: 16, color: _muted),
      SizedBox(width: 8),
      Expanded(
        child: Text(
          'Consent data is cleared automatically when a compliance check fails.',
          style: TextStyle(color: _muted, fontSize: 12.5, height: 1.4),
        ),
      ),
    ],
  );
}
