import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/locked_feature_gate.dart';
import '../../../shared/widgets/step_help.dart';
import '../../guide/domain/step_help_content.dart';
import '../state/client_detail_provider.dart';
import 'tabs/requirements_tab.dart';

// "Rishte ki pasand" — the old Requirements tab as its own screen, opened
// from Overview (and from the end of registration). Requirements live on the
// lead, not the profile, so they can be filled before registration too and
// keep driving the Shortlist's automatic filters either way.
class RequirementsScreen extends ConsumerWidget {
  final int leadId;
  const RequirementsScreen({super.key, required this.leadId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(clientDetailProvider(leadId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.requirementsScreenTitle),
        actions: const [StepHelpButton(step: HelpStep.requirements)],
      ),
      body: SafeArea(
        child: AsyncValueView(
          loading: async.isLoading,
          error: async.error,
          data: async.valueOrNull,
          onRetry: () => ref.invalidate(clientDetailProvider(leadId)),
          builder: (client) => Column(
            children: [
              const StepHelpStrip(step: HelpStep.requirements),
              // Same trainee-access gate the old Requirements tab had.
              Expanded(child: LockedFeatureGate(featureKey: 'requirements', child: RequirementsTab(leadId: leadId, client: client))),
            ],
          ),
        ),
      ),
    );
  }
}
