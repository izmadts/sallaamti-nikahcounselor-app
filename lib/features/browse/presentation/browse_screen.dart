import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/input/smart_input.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/brand_top_bar.dart';
import '../../../shared/widgets/match_score_badge.dart';
import '../../../shared/widgets/step_help.dart';
import '../../auth/state/auth_controller.dart';
import '../../clients/presentation/client_list_screen.dart';
import '../../clients/state/client_detail_provider.dart';
import '../../guide/domain/step_help_content.dart';
import '../data/browse_repository.dart';

final browseRepositoryProvider = Provider((ref) => BrowseRepository(ref.watch(apiClientProvider)));

final browseFilterProvider = StateProvider.autoDispose<Map<String, String>>((ref) => {});

// Same canonical list the registration wizard's Education step and the
// Requirements tab's own Education field use (resources/views/nikah/wizard/
// step-basic.blade.php) — a free-text filter here almost never matched a
// real stored value.
const _educationLevels = {
  'Matric / O-Levels': 'Matric / O-Levels',
  'Intermediate / A-Levels': 'Intermediate / A-Levels',
  "Bachelor's": "Bachelor's",
  "Master's": "Master's",
  'MPhil / MS': 'MPhil / MS',
  'PhD': 'PhD',
  'Madrassah / Islamic Education': 'Madrassah / Islamic Education',
};

// Keyed by forLeadId so a plain browse (null) and a pick-mode browse for a
// specific client never share a cached result — the server includes a
// match_score per candidate only when a lead_id is sent.
final browseListProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, int?>((ref, forLeadId) {
  final filters = ref.watch(browseFilterProvider);
  final query = {...filters, if (forLeadId != null) 'lead_id': forLeadId.toString()};
  return ref.watch(browseRepositoryProvider).index(query);
});

// When forLeadId is set, each card shows an "add to shortlist" (or, if
// forBatchId is also set, "add to batch") action instead of just browsing —
// same screen, two purposes, since the underlying candidate list and
// filters are identical either way.
class BrowseScreen extends ConsumerStatefulWidget {
  final int? forLeadId;
  final int? forBatchId;
  const BrowseScreen({super.key, this.forLeadId, this.forBatchId});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends ConsumerState<BrowseScreen> {
  // Guards against re-seeding on every rebuild (the filter fields below
  // would otherwise keep snapping back to the server's defaults even after
  // the counselor edits one of them) — once per screen visit is enough.
  bool _seededFromServer = false;

  Future<void> _addToShortlist(BuildContext context, WidgetRef ref, int profileId) async {
    try {
      await ref.read(clientRepositoryProvider).addToShortlist(widget.forLeadId!, profileId);
      ref.invalidate(clientDetailProvider(widget.forLeadId!));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.shortlistAdd)));
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  Future<void> _addToBatch(BuildContext context, WidgetRef ref, int profileId) async {
    try {
      await ref.read(clientRepositoryProvider).addProposal(widget.forLeadId!, widget.forBatchId!, profileId);
      ref.invalidate(clientDetailProvider(widget.forLeadId!));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.batchAddCandidate)));
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(browseListProvider(widget.forLeadId));
    final filters = ref.watch(browseFilterProvider);
    final isPickMode = widget.forLeadId != null;

    // Seeds the filter fields from the server's applied_filters the first
    // time a pick-mode load comes back with any — so the counselor sees why
    // the list is narrowed instead of empty-looking fields. Guarded to once
    // per visit; overriding a field after that is a deliberate override,
    // not something to re-seed. gender_locked is excluded here (read
    // separately below) — it's not a real query param, just the hard-locked
    // opposite gender the server enforces for a pick-mode browse.
    //
    // `is Map` (not `as Map?`) on purpose: PHP serializes a genuinely empty
    // array as JSON `[]`, not `{}` — a plain browse with zero filters set
    // decodes applied_filters as an empty List here, and `as Map?` throws
    // on a non-null non-Map value regardless of the `?`. Found 15 Nov 2026
    // on a live device: this blanked the whole Browse tab on first open,
    // every time, before any filter was ever touched. Fixed server-side too
    // (NikahBrowseController now always sends an object), but this still
    // needs to survive talking to production before that deploy lands.
    final appliedFiltersRaw = ref.watch(browseListProvider(widget.forLeadId)).valueOrNull?['applied_filters'];
    final lockedGender = appliedFiltersRaw is Map ? appliedFiltersRaw['gender_locked'] as String? : null;
    if (isPickMode) {
      ref.listen(browseListProvider(widget.forLeadId), (previous, next) {
        if (_seededFromServer) return;
        final appliedRaw = next.valueOrNull?['applied_filters'];
        if (appliedRaw is! Map || appliedRaw.isEmpty) return;
        _seededFromServer = true;
        final current = ref.read(browseFilterProvider);
        ref.read(browseFilterProvider.notifier).state = {
          ...current,
          for (final entry in appliedRaw.entries.where((e) => e.key != 'gender_locked')) entry.key as String: entry.value.toString(),
        };
      });
    }

    return Scaffold(
      // Pick mode is a focused sub-task (choosing a candidate for a
      // specific batch), reached by pushing over whatever screen the
      // counselor was already on — a back button and specific title fit
      // better there than the shared brand bar the 4 other root tabs use.
      appBar: isPickMode ? AppBar(title: Text(l10n.browseTitle)) : const BrandTopBar(),
      body: Column(
        children: [
          const StepHelpStrip(step: HelpStep.browse),
          // Interests moved under "Matches" (4-tab bar, 28 Nov 2026) —
          // one big tap away from the matches list itself.
          if (!isPickMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.favorite_rounded),
                  label: Text(l10n.browseOpenInterests, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  onPressed: () => context.go('/interests'),
                ),
              ),
            ),
          // Owner (28 Nov 2026): look a profile up directly by its Profile #.
          // An exact lookup replaces the other filters (the server also
          // ignores the client's saved preferences for it).
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: TextFormField(
              key: ValueKey('profile-id-${filters['profile_id']}'),
              initialValue: filters['profile_id'],
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                labelText: l10n.browseProfileNumber,
                hintText: '1234',
                prefixIcon: const Icon(Icons.tag_rounded),
                isDense: true,
                suffixIcon: filters['profile_id'] == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => ref.read(browseFilterProvider.notifier).state = {...filters}..remove('profile_id'),
                      ),
              ),
              onFieldSubmitted: (v) {
                final id = v.replaceAll(RegExp(r'[^0-9]'), '');
                ref.read(browseFilterProvider.notifier).state = id.isEmpty ? ({...filters}..remove('profile_id')) : {'profile_id': id};
              },
            ),
          ),
          // The server-side browse filter (Api\V1\Matchmaker\
          // NikahBrowseController::index()) always accepted sect,
          // marital_status, min_age and max_age too — this screen just
          // never exposed them, leaving a counselor stuck scrolling the
          // full unfiltered list to narrow by anything beyond gender/city.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                Expanded(
                  // Owner, 15 Nov 2026: opposite-gender-only when picking for
                  // a specific client is now a hard server rule the counselor
                  // can't override — showing an editable dropdown here would
                  // be a lie (any value they pick gets silently overruled).
                  // A locked indicator instead of a plain-browse dropdown.
                  child: isPickMode
                      ? InputDecorator(
                          decoration: InputDecoration(labelText: l10n.browseFilterGender, isDense: true),
                          child: Text(
                            lockedGender == 'female' ? 'Female (locked)' : (lockedGender == 'male' ? 'Male (locked)' : '—'),
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        )
                      : DropdownButtonFormField<String>(
                          // `initialValue` only ever applies on this widget's
                          // first build — without a key tied to the value, a
                          // later change to `filters` (the server's
                          // applied_filters seed, or clearing filters) wouldn't
                          // be reflected here even though the query itself
                          // already re-ran with the new value.
                          key: ValueKey('gender-${filters['gender']}'),
                          initialValue: filters['gender'],
                          decoration: InputDecoration(labelText: l10n.browseFilterGender, isDense: true),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('Any')),
                            DropdownMenuItem(value: 'male', child: Text('Male')),
                            DropdownMenuItem(value: 'female', child: Text('Female')),
                          ],
                          onChanged: (v) {
                            final next = {...filters};
                            if (v == null) {
                              next.remove('gender');
                            } else {
                              next['gender'] = v;
                            }
                            ref.read(browseFilterProvider.notifier).state = next;
                          },
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('city-${filters['city']}'),
                    initialValue: filters['city'],
                    decoration: InputDecoration(labelText: l10n.browseFilterCity, isDense: true),
                    onFieldSubmitted: (v) => ref.read(browseFilterProvider.notifier).state = {...filters, 'city': v},
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey('sect-${filters['sect']}'),
                    initialValue: filters['sect'],
                    decoration: const InputDecoration(labelText: 'Sect', isDense: true),
                    onFieldSubmitted: (v) => ref.read(browseFilterProvider.notifier).state = {...filters, 'sect': v},
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('marital_status-${filters['marital_status']}'),
                    initialValue: filters['marital_status'],
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Marital Status', isDense: true),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('Any')),
                      DropdownMenuItem(value: 'never_married', child: Text('Never Married')),
                      DropdownMenuItem(value: 'married', child: Text('Married')),
                      DropdownMenuItem(value: 'divorced', child: Text('Divorced')),
                      DropdownMenuItem(value: 'widowed', child: Text('Widowed')),
                      // Was 'separate' — didn't match any real profile's
                      // marital_status ('separated'), so picking this
                      // always returned zero results. Fixed 15 Nov 2026.
                      DropdownMenuItem(value: 'separated', child: Text('Separated')),
                    ],
                    onChanged: (v) {
                      final next = {...filters};
                      if (v == null) {
                        next.remove('marital_status');
                      } else {
                        next['marital_status'] = v;
                      }
                      ref.read(browseFilterProvider.notifier).state = next;
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey('min_age-${filters['min_age']}'),
                    initialValue: filters['min_age'],
                    decoration: const InputDecoration(labelText: 'Min Age', isDense: true),
                    keyboardType: TextInputType.number,
                    inputFormatters: wholeNumberFormatters(maxDigits: 2),
                    onFieldSubmitted: (v) => ref.read(browseFilterProvider.notifier).state = {...filters, 'min_age': v},
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('max_age-${filters['max_age']}'),
                    initialValue: filters['max_age'],
                    decoration: const InputDecoration(labelText: 'Max Age', isDense: true),
                    keyboardType: TextInputType.number,
                    inputFormatters: wholeNumberFormatters(maxDigits: 2),
                    onFieldSubmitted: (v) => ref.read(browseFilterProvider.notifier).state = {...filters, 'max_age': v},
                  ),
                ),
              ],
            ),
          ),
          // Education/Country — the server-side filter (mirrors the web
          // matchmaker panel's own index()) always accepted these too, just
          // never exposed here, same gap as the row above.
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Expanded(
                  // Was free text — a counselor had to type an education
                  // level exactly matching what's stored (e.g. "Matric /
                  // O-Levels") with zero hint of the real values, so it
                  // almost never actually matched anything. Dropdown now,
                  // same list as the Requirements tab's own Education field.
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('education-${filters['education']}'),
                    initialValue: filters['education'],
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Education', isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any')),
                      ..._educationLevels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))),
                    ],
                    onChanged: (v) {
                      final next = {...filters};
                      if (v == null) {
                        next.remove('education');
                      } else {
                        next['education'] = v;
                      }
                      ref.read(browseFilterProvider.notifier).state = next;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('country-${filters['country']}'),
                    initialValue: filters['country'],
                    decoration: const InputDecoration(labelText: 'Country', isDense: true),
                    onFieldSubmitted: (v) => ref.read(browseFilterProvider.notifier).state = {...filters, 'country': v},
                  ),
                ),
                if (filters.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Clear filters',
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    onPressed: () => ref.read(browseFilterProvider.notifier).state = {},
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: AsyncValueView(
              loading: async.isLoading,
              error: async.error,
              data: async.valueOrNull,
              onRetry: () => ref.invalidate(browseListProvider(widget.forLeadId)),
              builder: (data) {
                final profiles = List<Map<String, dynamic>>.from((data['profiles'] as List).map((e) => Map<String, dynamic>.from(e as Map)));
                if (profiles.isEmpty) {
                  // Owner, 24 Dec 2026: a counselor's list is only the
                  // client's requirement matches; the server says why it
                  // is empty (not verified, no requirements, ...).
                  final message = data['message'] is String ? data['message'] as String : null;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(message ?? l10n.browseEmpty, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700, fontSize: 15)),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: profiles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final p = profiles[i];
                    final score = MatchScore.fromJson(p['match_score']);
                    return Card(
                      child: ListTile(
                        // Pick mode used to only offer the "+" quick-add
                        // action — no way to open the full profile first,
                        // so a counselor had to add a candidate blind just
                        // to see anything beyond this summary row.
                        onTap: () => context.push('/browse/${p['id']}${widget.forLeadId != null ? '?forLeadId=${widget.forLeadId}' : ''}'),
                        leading: GenderBadge(gender: p['gender'] as String?),
                        title: Text('${p['age']} yrs, ${p['city'] ?? '—'}'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text([p['sect'], p['profession']].where((e) => e != null).join(' · ')),
                            Text('Profile #${p['id']}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                            const SizedBox(height: 4),
                            TrustStatusBadge(verificationStatus: p['verification_status'] as String?, paymentStatus: p['payment_status'] as String?),
                            if (score != null) ...[
                              const SizedBox(height: 4),
                              MatchScoreBadge(score: score, small: true),
                            ],
                          ],
                        ),
                        trailing: isPickMode
                            ? IconButton(
                                icon: const Icon(Icons.add_circle, color: MatchmakerTheme.plum),
                                onPressed: () => widget.forBatchId != null ? _addToBatch(context, ref, p['id'] as int) : _addToShortlist(context, ref, p['id'] as int),
                              )
                            : const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Mirrors the web member-facing trust badges (NikahProfile::trustBadges(),
// resources/views/nikah/partials/profile-card.blade.php) in the 3 states a
// counselor actually needs to tell apart here — matchmakerVisible() shows
// every opted-in profile regardless of review state, so without this a
// counselor could shortlist/propose a profile that hasn't even finished
// paying its own verification fee yet, same as a fully-verified one.
class TrustStatusBadge extends StatelessWidget {
  final String? verificationStatus;
  final String? paymentStatus;
  const TrustStatusBadge({super.key, required this.verificationStatus, required this.paymentStatus});

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    if (verificationStatus == 'verified') {
      label = '✅ Trusted';
      color = Colors.green.shade600;
    } else if (paymentStatus == 'unpaid') {
      label = '⚪ Incomplete';
      color = Colors.grey.shade600;
    } else {
      label = '⏳ Pending';
      color = Colors.amber.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
