import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/support/representative_contact.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/brand_top_bar.dart';
import '../../../shared/widgets/first_visit_coach.dart';
import '../../../shared/widgets/step_help.dart';
import '../../../shared/widgets/verification_status.dart';
import '../../attendance/presentation/presence_card.dart';
import '../../attendance/state/attendance_providers.dart';
import '../../auth/state/auth_controller.dart';
import '../../guide/domain/step_help_content.dart';
import '../../../core/api/api_exception.dart';
import '../../clients/data/client_repository.dart';
import '../../clients/presentation/client_list_screen.dart';
import '../../clients/presentation/lead_follow_up.dart';
import '../data/dashboard_repository.dart';
import 'my_work_card.dart';

// "Aaj ka kaam" (owner-approved plan, 28 Nov 2026): instead of six number
// tiles that need reading and interpreting, the home screen is a list of
// today's tasks — one card per client, one big coloured button that does
// the next thing. The old numbers stay available under "My report".
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(dashboardProvider);
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      appBar: const BrandTopBar(),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(presenceProvider);
          ref.invalidate(myWorkProvider);
          return ref.refresh(dashboardProvider.future);
        },
        child: AsyncValueView(
          loading: async.isLoading,
          error: async.error,
          data: async.valueOrNull,
          onRetry: () => ref.invalidate(dashboardProvider),
          builder: (data) => CoachTrigger(
            tourKey: 'today',
            texts: (l10n) => [l10n.coachHelpStrip, l10n.coachTaskButton],
            builder: (context, keys) => ListView(
            padding: EdgeInsets.zero,
            children: [
              KeyedSubtree(key: keys[0], child: const StepHelpStrip(step: HelpStep.today)),
              // Online / Break / Offline and today's figures (28 Dec 2026).
              const PresenceCard(),
              // "My work" with periods, like the website (29 Dec 2026).
              const MyWorkCard(),
              // Owner, 29 Dec 2026: a new client and their profile in one go.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFBE185D), padding: const EdgeInsets.symmetric(vertical: 14)),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text('💍 ${l10n.newNikahProfile}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  onPressed: () => context.push('/clients/new?profile=1'),
                ),
              ),
              // Customer service: the Verify queue one tap away.
              if (user?.isCsr ?? false)
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  color: Colors.indigo.shade600,
                  child: ListTile(
                    leading: const Icon(Icons.fact_check_rounded, color: Colors.white),
                    title: Text(l10n.verifyQueueTitle, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
                    subtitle: Text(l10n.verifyQueueSub, style: const TextStyle(color: Colors.white70)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.white),
                    onTap: () => context.push('/verify-queue'),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  user != null ? l10n.todayGreeting(user.name) : l10n.navToday,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  data.tasks.isEmpty ? l10n.todayNoTasks : l10n.todayTaskCount(data.tasks.length),
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                ),
              ),
              // Trainee-access addendum (15/16 Nov 2026) — only shown at
              // Training, where the quiz/promotion actually matters.
              if (user?.ncStage == 'training')
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  color: MatchmakerTheme.plum.withValues(alpha: 0.08),
                  child: ListTile(
                    leading: const Icon(Icons.school_outlined, color: MatchmakerTheme.plum),
                    title: Text(l10n.dashboardTrainingBanner, style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/training-guide'),
                  ),
                ),
              // Owner, 24 Dec 2026: the lead cards sit on top; tapping one
              // lists its clients right below (calls due first by default).
              _LeadPanels(stats: data.stats),
              if (data.tasks.isEmpty) const _AllDoneCard(),
              for (final (i, task) in data.tasks.indexed) _TaskCard(task: task, buttonKey: i == 0 ? keys[1] : null),
              // Older backend (no tasks yet): keep the follow-ups list.
              if (data.tasks.isEmpty && data.followUps.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(l10n.followUpsDueTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
                for (final lead in data.followUps)
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: ListTile(
                      title: Text(lead['name'] as String),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/clients/${lead['id']}'),
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              _ReportSection(data: data),
              const SizedBox(height: 24),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final Map<String, dynamic> task;
  final Key? buttonKey;
  const _TaskCard({required this.task, this.buttonKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final leadId = task['id'] as int;
    final name = task['name'] as String? ?? '';
    final phone = task['phone'] as String?;
    final profileId = task['nikah_profile_id'] as int?;
    final state = VerificationState.of(task);
    final isMale = task['gender'] == 'male';

    final (subtitle, buttonLabel, buttonIcon, buttonColor, onPressed) = switch (task['task'] as String?) {
      'call' => (
          l10n.taskCallSub,
          l10n.taskCall,
          Icons.call_rounded,
          Colors.green.shade700,
          () => phone == null ? context.push('/clients/$leadId') : launchUrl(Uri.parse('tel:$phone')),
        ),
      'register' => (l10n.taskRegisterSub, l10n.vsRegisterButton, Icons.app_registration_rounded, Colors.blueGrey.shade700, () => context.push('/clients/$leadId/profile')),
      'verify' => (
          state == VerificationState.rejected ? l10n.vsRejected : l10n.taskVerifySub,
          l10n.vsTellRepresentative,
          Icons.chat_rounded,
          Colors.orange.shade800,
          () => contactRepresentative(context, ref, clientName: name, profileId: profileId),
        ),
      'requirements' => (l10n.taskRequirementsSub, l10n.taskRequirements, Icons.checklist_rounded, MatchmakerTheme.plum, () => context.push('/clients/$leadId/requirements')),
      'package' => (l10n.taskPackageSub, l10n.pkgSelect, Icons.workspace_premium_rounded, MatchmakerTheme.plumDark, () => context.push('/clients/$leadId/package-payment')),
      'shortlist' => (l10n.taskShortlistSub, l10n.taskShortlist, Icons.search_rounded, MatchmakerTheme.plum, () => context.push('/browse-pick?forLeadId=$leadId')),
      'send' => (l10n.taskSendSub, l10n.taskSend, Icons.send_rounded, MatchmakerTheme.plum, () => context.push('/clients/$leadId')),
      _ => (l10n.taskOpenSub, l10n.taskOpen, Icons.open_in_new_rounded, MatchmakerTheme.plum, () => context.push('/clients/$leadId')),
    };

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: buttonColor.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => context.push('/clients/$leadId'),
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: (isMale ? Colors.blue : MatchmakerTheme.plum).withValues(alpha: 0.15),
                    child: Text(
                      name.isNotEmpty ? name.characters.first.toUpperCase() : '?',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: isMale ? Colors.blue.shade700 : MatchmakerTheme.plum),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(subtitle, style: TextStyle(fontSize: 14.5, color: Colors.grey.shade700)),
                        const SizedBox(height: 6),
                        VerificationChip(state: state),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    key: buttonKey,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      icon: Icon(buttonIcon, size: 24),
                      label: Text(buttonLabel),
                      onPressed: onPressed,
                    ),
                  ),
                ),
                // Asking preferences and taking the package payment both
                // start with a call to the client (owner, 28 Nov 2026).
                if (phone != null && const ['requirements', 'package'].contains(task['task'])) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: IconButton.filled(
                      style: IconButton.styleFrom(backgroundColor: Colors.green.shade700, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      tooltip: l10n.taskCall,
                      icon: const Icon(Icons.call_rounded, color: Colors.white),
                      onPressed: () => launchUrl(Uri.parse('tel:$phone')),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.task_alt_rounded, size: 56, color: Colors.green.shade600),
            const SizedBox(height: 8),
            Text(l10n.todayAllDone, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(l10n.clientsAddNew),
              onPressed: () => context.push('/clients/new'),
            ),
          ],
        ),
      ),
    );
  }
}

// The old dashboard numbers and recent activity, folded away under "My
// report" so they don't crowd the task list.
class _ReportSection extends StatelessWidget {
  final DashboardData data;
  const _ReportSection({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ExpansionTile(
        leading: const Icon(Icons.bar_chart_rounded, color: MatchmakerTheme.plum),
        title: Text(l10n.todayMyReport, style: const TextStyle(fontWeight: FontWeight.w700)),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.9,
            children: [
              _StatTile(label: l10n.statAwaitingResponse, value: data.stats['awaiting_response'] ?? 0, color: Colors.blueGrey),
              _StatTile(label: l10n.statInterestedThisWeek, value: data.stats['interested_this_week'] ?? 0, color: Colors.teal),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(l10n.recentActivityTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
          const SizedBox(height: 6),
          if (data.recentActivity.isEmpty)
            Text(l10n.noRecentActivity, style: TextStyle(color: Colors.grey.shade600))
          else
            for (final event in data.recentActivity)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history, color: MatchmakerTheme.plum),
                title: Text(event['description'] as String),
              ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const _StatTile({required this.label, required this.value, required this.color, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.all(12),
      transform: selected ? Matrix4.translationValues(0, -3, 0) : Matrix4.identity(),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: selected ? Border.all(color: Colors.black87, width: 2.5) : null,
        boxShadow: selected ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10, offset: const Offset(0, 4))] : null,
      ),
      // Two-line labels could overflow this fixed-aspect-ratio tile on
      // narrower devices or larger font scales — scale down rather than clip.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$value', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      ),
    );
  }
}

final _dashPanelSelectedProvider = StateProvider<DashPanel?>((ref) => DashPanel.due);

class _LeadPanels extends ConsumerWidget {
  final Map<String, int> stats;
  const _LeadPanels({required this.stats});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selected = ref.watch(_dashPanelSelectedProvider);

    void toggle(DashPanel p) => ref.read(_dashPanelSelectedProvider.notifier).state = selected == p ? null : p;

    final tiles = [
      (DashPanel.due, l10n.statFollowUpsDue, stats['follow_ups_due'] ?? 0, Colors.red.shade600),
      (DashPanel.fresh, l10n.statNewLeads, stats['new_leads'] ?? 0, Colors.blue.shade600),
      (DashPanel.registered, l10n.statRegistered, stats['registered_leads'] ?? 0, Colors.green.shade600),
      (DashPanel.batches, l10n.statActiveBatches, stats['active_batches'] ?? 0, MatchmakerTheme.gold),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.dashMyLeads, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text(l10n.dashTapToSee, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: [
              for (final (panel, label, value, color) in tiles)
                _StatTile(label: label, value: value, color: color, selected: selected == panel, onTap: () => toggle(panel)),
            ],
          ),
          if (selected != null) ...[
            const SizedBox(height: 12),
            _PanelList(panel: selected),
          ],
        ],
      ),
    );
  }
}

class _PanelList extends ConsumerWidget {
  final DashPanel panel;
  const _PanelList({required this.panel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(dashboardPanelProvider(panel));

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: MatchmakerTheme.plum)),
      ),
      error: (e, _) => InlineErrorBanner(message: e is ApiException ? e.displayMessage : l10n.errorGeneric),
      data: (clients) {
        if (clients.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.dashPanelEmpty, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in clients) LeadCard(client: c, margin: const EdgeInsets.only(bottom: 8)),
            TextButton.icon(
              icon: const Icon(Icons.list_alt_rounded),
              label: Text(l10n.dashSeeAll, style: const TextStyle(fontWeight: FontWeight.w700)),
              onPressed: () {
                final filter = switch (panel) {
                  DashPanel.due => ClientRepository.dueFilter,
                  DashPanel.fresh => 'new',
                  DashPanel.registered => ClientRepository.registeredFilter,
                  DashPanel.batches => ClientRepository.activeBatchesFilter,
                };
                ref.read(clientListFilterProvider.notifier).state = (status: filter, search: '');
                context.go('/clients');
              },
            ),
          ],
        );
      },
    );
  }
}
