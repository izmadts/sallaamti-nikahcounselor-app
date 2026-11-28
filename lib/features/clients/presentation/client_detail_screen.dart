import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/locked_feature_gate.dart';
import '../../../shared/widgets/step_help.dart';
import '../../../shared/widgets/verification_status.dart';
import '../../guide/domain/step_help_content.dart';
import '../state/client_detail_provider.dart';
import 'tabs/batches_tab.dart';
import 'tabs/messages_tab.dart';
import 'tabs/overview_tab.dart';
import 'tabs/shortlist_tab.dart';

// Owner decision (28 Nov 2026): 6 tabs became 4 — Overview (with
// Registration and Requirements inside it) → Shortlist → Proposals (batches
// live inside it) → Messages. Consent is gone (recorded automatically by
// the backend); Requirements opens from Overview. Shortlist and Proposals
// stay locked until customer service has verified the client.
class ClientDetailScreen extends ConsumerWidget {
  final int leadId;
  const ClientDetailScreen({super.key, required this.leadId});

  static const _helpForTab = [HelpStep.overview, HelpStep.shortlist, HelpStep.proposals, HelpStep.messages];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(clientDetailProvider(leadId));
    final unread = async.value?['unread_message_count'] as int? ?? 0;
    final client = async.valueOrNull;
    final locked = client != null && !VerificationState.of(client).canWork;

    return DefaultTabController(
      length: 4,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(client?['name'] as String? ?? '...'),
            actions: [
              // Help for whichever tab is open right now.
              IconButton(
                tooltip: l10n.helpWhatToDo,
                icon: const Icon(Icons.help_rounded),
                onPressed: () => showStepHelp(context, _helpForTab[DefaultTabController.of(context).index]),
              ),
            ],
            bottom: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              tabs: [
                Tab(icon: const Icon(Icons.person_rounded), text: l10n.clientTabOverview),
                Tab(icon: Icon(locked ? Icons.lock_rounded : Icons.star_rounded), text: l10n.clientTabShortlist),
                Tab(icon: Icon(locked ? Icons.lock_rounded : Icons.favorite_rounded), text: l10n.clientTabProposals),
                Tab(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.chat_rounded),
                  ),
                  text: l10n.clientTabMessages,
                ),
              ],
            ),
          ),
          // Tab bodies put their action buttons directly in the body rather
          // than `bottomNavigationBar` — Scaffold only insets that latter
          // slot from the system nav bar, so SafeArea keeps them clear of
          // on-screen (3-button) navigation.
          body: SafeArea(
            child: AsyncValueView(
              loading: async.isLoading,
              error: async.error,
              data: client,
              onRetry: () => ref.invalidate(clientDetailProvider(leadId)),
              builder: (client) => TabBarView(
                children: [
                  _WithHelp(step: HelpStep.overview, child: OverviewTab(leadId: leadId, client: client)),
                  _WithHelp(
                    step: HelpStep.shortlist,
                    // Trainee-access gate (stage-based) first, then the
                    // customer-service verification lock.
                    child: LockedFeatureGate(
                      featureKey: 'shortlist',
                      child: LockedUntilVerified(leadId: leadId, client: client, child: ShortlistTab(leadId: leadId, client: client)),
                    ),
                  ),
                  _WithHelp(
                    step: HelpStep.proposals,
                    child: LockedFeatureGate(
                      featureKey: 'proposal_batch',
                      child: LockedUntilVerified(leadId: leadId, client: client, child: BatchesTab(leadId: leadId, client: client)),
                    ),
                  ),
                  _WithHelp(step: HelpStep.messages, child: MessagesTab(leadId: leadId)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WithHelp extends StatelessWidget {
  final HelpStep step;
  final Widget child;
  const _WithHelp({required this.step, required this.child});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          StepHelpStrip(step: step),
          Expanded(child: child),
        ],
      );
}
