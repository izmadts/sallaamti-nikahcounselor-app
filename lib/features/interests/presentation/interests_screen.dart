import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/step_help.dart';
import '../../auth/state/auth_controller.dart';
import '../../guide/domain/step_help_content.dart';
import '../data/interest_repository.dart';

final interestRepositoryProvider = Provider((ref) => InterestRepository(ref.watch(apiClientProvider)));

final interestsProvider = FutureProvider.autoDispose((ref) => ref.watch(interestRepositoryProvider).index());

List<Map<String, dynamic>> _rows(dynamic list) =>
    list is List ? list.map((e) => Map<String, dynamic>.from(e as Map)).toList() : <Map<String, dynamic>>[];

// Owner, 27 Dec 2026: the counselor's inbox of proposals for their clients.
// "Received": someone sent my client an interest; the card shows my client
// and the sender's details (no name/photo/contact), the sender's full
// profile opens, and Accept / Decline ask once whether the family agreed.
// "Sent": interests my clients sent in the last 60 days and the answer.
class InterestsScreen extends ConsumerWidget {
  const InterestsScreen({super.key});

  Future<void> _respond(BuildContext context, WidgetRef ref, Map<String, dynamic> interest, bool accept) async {
    final l10n = AppLocalizations.of(context)!;
    final name = (interest['receiver'] as Map)['name']?.toString() ?? '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(accept ? l10n.interestAcceptConfirmTitle(name) : l10n.interestDeclineConfirmTitle(name)),
        content: Text(accept ? l10n.interestAcceptConfirmBody : l10n.interestDeclineConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(accept ? l10n.interestAccept : l10n.interestDecline),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    try {
      final repo = ref.read(interestRepositoryProvider);
      final id = interest['id'] as int;
      final res = accept ? await repo.accept(id) : await repo.decline(id);
      ref.invalidate(interestsProvider);
      final message = res['message']?.toString();
      if (message != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(interestsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navInterests),
          leading: BackButton(onPressed: () => context.go('/dashboard')),
          actions: const [StepHelpButton(step: HelpStep.interests)],
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: l10n.interestsTabReceived),
              Tab(text: l10n.interestsTabSent),
            ],
          ),
        ),
        body: AsyncValueView(
          loading: async.isLoading,
          error: async.error,
          data: async.valueOrNull,
          onRetry: () => ref.invalidate(interestsProvider),
          builder: (data) {
            final received = _rows(data['interests']);
            final sent = _rows(data['sent']);
            return TabBarView(
              children: [
                _list(
                  ref,
                  empty: l10n.interestsEmpty,
                  items: received,
                  builder: (i) => _ReceivedCard(interest: i, onRespond: (accept) => _respond(context, ref, i, accept)),
                ),
                _list(ref, empty: l10n.interestsSentEmpty, items: sent, builder: (i) => _SentCard(interest: i)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(WidgetRef ref, {required String empty, required List<Map<String, dynamic>> items, required Widget Function(Map<String, dynamic>) builder}) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(interestsProvider.future),
      child: items.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 120),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(empty, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => builder(items[i]),
            ),
    );
  }
}

class _ReceivedCard extends StatelessWidget {
  final Map<String, dynamic> interest;
  final void Function(bool accept) onRespond;
  const _ReceivedCard({required this.interest, required this.onRespond});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final client = Map<String, dynamic>.from(interest['receiver'] as Map);
    final other = Map<String, dynamic>.from(interest['sender'] as Map);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ClientRow(client: client, label: l10n.interestFor(client['name']?.toString() ?? '—')),
            const SizedBox(height: 10),
            Text(l10n.interestFrom, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            OtherProfileBox(profile: other),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.interestAskFamilyHint, style: TextStyle(fontSize: 12, color: Colors.grey.shade700))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => onRespond(false), child: Text(l10n.interestDecline))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () => onRespond(true), child: Text(l10n.interestAccept))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SentCard extends StatelessWidget {
  final Map<String, dynamic> interest;
  const _SentCard({required this.interest});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final client = Map<String, dynamic>.from(interest['client'] as Map);
    final other = Map<String, dynamic>.from(interest['other'] as Map);
    final (label, color) = switch (interest['status']) {
      'accepted' => (l10n.interestStatusAccepted, const Color(0xFF16A34A)),
      'declined' => (l10n.interestStatusDeclined, const Color(0xFFDC2626)),
      _ => (l10n.interestStatusPending, const Color(0xFFB8962E)),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: _ClientRow(client: client, label: l10n.interestSentBy(client['name']?.toString() ?? '—'))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                  child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OtherProfileBox(profile: other),
          ],
        ),
      ),
    );
  }
}

// My client: name, age/city, and a tap to their client page.
class _ClientRow extends StatelessWidget {
  final Map<String, dynamic> client;
  final String label;
  const _ClientRow({required this.client, required this.label});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final leadId = client['lead_id'] as int?;
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: leadId == null ? null : () => context.push('/clients/$leadId'),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: primary.withValues(alpha: 0.12),
            child: Icon(client['gender'] == 'female' ? Icons.face_3 : Icons.face, color: primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  l10n.interestAgeCity('${client['age'] ?? '—'}', client['city']?.toString() ?? '—'),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          if (leadId != null) Icon(Icons.chevron_right, color: Colors.grey.shade500),
        ],
      ),
    );
  }
}

/// The other side of an interest: redacted facts (no name, photo or contact)
/// and a button to their full profile (GET matchmaker/browse/{id}).
class OtherProfileBox extends StatelessWidget {
  final Map<String, dynamic> profile;
  const OtherProfileBox({super.key, required this.profile});

  static String _marital(AppLocalizations l10n, String? v) => switch (v) {
        'never_married' => l10n.maritalNeverMarried,
        'divorced' => l10n.maritalDivorced,
        'widowed' => l10n.maritalWidowed,
        'separated' => l10n.maritalSeparated,
        'married' => l10n.maritalMarried,
        null || '' => '',
        _ => v.replaceAll('_', ' '),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final id = profile['id'];
    String part(dynamic v) => (v ?? '').toString().trim();
    final line1 = [part(profile['sect']), _marital(l10n, profile['marital_status'] as String?), part(profile['height'])]
        .where((s) => s.isNotEmpty)
        .join(' · ');
    final line2 = [part(profile['education']), part(profile['profession'])].where((s) => s.isNotEmpty).join(' · ');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF5F7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBD9DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.interestAgeCity('${profile['age'] ?? '—'}', part(profile['city']).isEmpty ? '—' : part(profile['city'])),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
              if (profile['verification_status'] == 'verified')
                Text(l10n.interestVerifiedBadge, style: const TextStyle(color: Color(0xFF16A34A), fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
          if (line1.isNotEmpty) ...[const SizedBox(height: 4), Text(line1, style: TextStyle(color: Colors.grey.shade800))],
          if (line2.isNotEmpty) ...[const SizedBox(height: 2), Text(line2, style: TextStyle(color: Colors.grey.shade800))],
          if (id != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                onPressed: () => context.push('/browse/$id'),
                icon: const Icon(Icons.person_search_outlined, size: 18),
                label: Text(l10n.interestViewProfile),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
