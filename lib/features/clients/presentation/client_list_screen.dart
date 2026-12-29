import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/brand_top_bar.dart';
import '../../../shared/widgets/first_visit_coach.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/step_help.dart';
import '../../guide/domain/step_help_content.dart';
import '../../auth/state/auth_controller.dart';
import '../data/client_repository.dart';
import 'lead_follow_up.dart';

final clientRepositoryProvider = Provider((ref) => ClientRepository(ref.watch(apiClientProvider)));

// Not autoDispose: the dashboard's "See all" sets it before opening the
// Clients tab.
final clientListFilterProvider = StateProvider((ref) => (status: '', search: ''));

class ClientListState {
  final List<Map<String, dynamic>> clients;
  final int page;
  final int lastPage;
  final bool loading;
  final bool loadingMore;
  final Object? error;
  // 29 Dec 2026: counts for the chips, the list total and the "My work"
  // number this list was opened from.
  final Map<String, dynamic> stats;
  final int total;
  final Map<String, dynamic>? metricFilter;

  const ClientListState({
    this.clients = const [],
    this.page = 1,
    this.lastPage = 1,
    this.loading = true,
    this.loadingMore = false,
    this.error,
    this.stats = const {},
    this.total = 0,
    this.metricFilter,
  });

  int? countFor(String key) {
    final byStatus = stats['by_status'];
    final v = switch (key) {
      '' => stats['all'],
      ClientRepository.dueFilter => stats['follow_ups_due'],
      ClientRepository.todayAssignedFilter => stats['today_assigned'],
      ClientRepository.todayChangedFilter => stats['today_changed'],
      _ => byStatus is Map ? (byStatus[key] ?? 0) : (stats.containsKey('all') ? 0 : null),
    };
    return v is num ? v.toInt() : null;
  }

  bool get hasMore => page < lastPage;

  ClientListState copyWith({
    List<Map<String, dynamic>>? clients,
    int? page,
    int? lastPage,
    bool? loading,
    bool? loadingMore,
    Object? error,
  }) =>
      ClientListState(
        clients: clients ?? this.clients,
        page: page ?? this.page,
        lastPage: lastPage ?? this.lastPage,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        error: error,
        stats: stats,
        total: total,
        metricFilter: metricFilter,
      );
}

// A counselor's lead list is paginated server-side (15/page — see
// Matchmaker\ClientController::index()), but the previous version of this
// screen never requested page 2+, so once a counselor passed 15 leads the
// rest were simply never fetched — it looked like the list "stopped
// scrolling" once the visible 15 ran out, when really there was nothing
// more on screen to scroll to.
class ClientListController extends StateNotifier<ClientListState> {
  final ClientRepository _repo;
  final ({String status, String search}) _filter;

  ClientListController(this._repo, this._filter) : super(const ClientListState()) {
    _load();
  }

  Future<void> _load() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final data = await _repo.index(status: _filter.status, search: _filter.search, page: 1);
      state = ClientListState(
        clients: List<Map<String, dynamic>>.from((data['clients'] as List).map((e) => Map<String, dynamic>.from(e as Map))),
        page: data['current_page'] as int? ?? 1,
        lastPage: data['last_page'] as int? ?? 1,
        loading: false,
        stats: data['stats'] is Map ? Map<String, dynamic>.from(data['stats'] as Map) : const {},
        total: (data['total'] as num?)?.toInt() ?? 0,
        metricFilter: data['metric_filter'] is Map ? Map<String, dynamic>.from(data['metric_filter'] as Map) : null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(loading: false, error: e);
    } catch (e) {
      state = state.copyWith(loading: false, error: e);
    }
  }

  Future<void> refresh() => _load();

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore) return;
    state = state.copyWith(loadingMore: true);
    try {
      final nextPage = state.page + 1;
      final data = await _repo.index(status: _filter.status, search: _filter.search, page: nextPage);
      final more = List<Map<String, dynamic>>.from((data['clients'] as List).map((e) => Map<String, dynamic>.from(e as Map)));
      state = state.copyWith(
        clients: [...state.clients, ...more],
        page: data['current_page'] as int? ?? nextPage,
        lastPage: data['last_page'] as int? ?? state.lastPage,
        loadingMore: false,
      );
    } on ApiException {
      // A failed "load more" shouldn't blank out the list already on
      // screen — just stop trying; the counselor can retry by scrolling
      // again, which calls loadMore() once more.
      state = state.copyWith(loadingMore: false);
    } catch (_) {
      state = state.copyWith(loadingMore: false);
    }
  }
}

final clientListProvider = StateNotifierProvider.autoDispose<ClientListController, ClientListState>((ref) {
  final filter = ref.watch(clientListFilterProvider);
  return ClientListController(ref.watch(clientRepositoryProvider), filter);
});

class ClientListScreen extends ConsumerStatefulWidget {
  const ClientListScreen({super.key});

  @override
  ConsumerState<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends ConsumerState<ClientListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  // Smart search (owner, 29 Dec 2026): the list searches 400 ms after the
  // counselor stops typing (3+ letters, or cleared); Enter still searches at once.
  Timer? _searchDebounce;

  void _search(String value, {bool now = false}) {
    _searchDebounce?.cancel();
    final v = value.trim();
    if (!now && v.isNotEmpty && v.length < 3) return;
    void run() {
      if (!mounted) return;
      final current = ref.read(clientListFilterProvider);
      if (current.search == v) return;
      ref.read(clientListFilterProvider.notifier).state = (status: current.status, search: v);
    }
    if (now) {
      run();
    } else {
      _searchDebounce = Timer(const Duration(milliseconds: 400), run);
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(clientListProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(clientListProvider);
    final filter = ref.watch(clientListFilterProvider);

    return CoachTrigger(
      tourKey: 'clients',
      texts: (l10n) => [l10n.coachClientsColours, l10n.coachAddClient],
      builder: (context, keys) => Scaffold(
      appBar: const BrandTopBar(),
      floatingActionButton: FloatingActionButton.extended(
        key: keys[1],
        onPressed: () => context.push('/clients/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.clientsAddNew),
      ),
      body: Column(
        children: [
          KeyedSubtree(key: keys[0], child: const StepHelpStrip(step: HelpStep.clients)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.clientsSearchHint,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              textInputAction: TextInputAction.search,
              onChanged: _search,
              onSubmitted: (v) => _search(v, now: true),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                // My reopen requests (28 Dec 2026): opens the list, not a filter.
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ActionChip(
                    avatar: const Icon(Icons.lock_open_rounded, size: 16, color: Colors.white),
                    label: Text(l10n.reopenRequestsChip, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    backgroundColor: const Color(0xFFD97706),
                    side: BorderSide.none,
                    onPressed: () => context.push('/reopen-requests'),
                  ),
                ),
                _StatusFilterChip(label: l10n.clientsAll, count: async.countFor(''), value: '', selected: filter.status, onSelect: (v) => ref.read(clientListFilterProvider.notifier).state = (status: v, search: filter.search)),
                _StatusFilterChip(label: '⏰ ${l10n.clientsCallsDue}', count: async.countFor(ClientRepository.dueFilter), value: ClientRepository.dueFilter, selected: filter.status, onSelect: (v) => ref.read(clientListFilterProvider.notifier).state = (status: v, search: filter.search)),
                // Owner, 28 Dec 2026: today's leads apart from all the old "New" ones.
                _StatusFilterChip(label: '📥 ${l10n.clientsGivenToday}', count: async.countFor(ClientRepository.todayAssignedFilter), value: ClientRepository.todayAssignedFilter, selected: filter.status, onSelect: (v) => ref.read(clientListFilterProvider.notifier).state = (status: v, search: filter.search)),
                _StatusFilterChip(label: '🔄 ${l10n.clientsChangedToday}', count: async.countFor(ClientRepository.todayChangedFilter), value: ClientRepository.todayChangedFilter, selected: filter.status, onSelect: (v) => ref.read(clientListFilterProvider.notifier).state = (status: v, search: filter.search)),
                for (final s in StatusChip.filterStatuses)
                  _StatusFilterChip(label: StatusChip.leadStatusLabel(l10n, s), count: async.countFor(s), value: s, selected: filter.status, onSelect: (v) => ref.read(clientListFilterProvider.notifier).state = (status: v, search: filter.search)),
              ],
            ),
          ),
          // A "My work" number opened this list (29 Dec 2026).
          if (async.metricFilter != null)
            _MetricBanner(
              filter: async.metricFilter!,
              total: async.total,
              onClear: () => ref.read(clientListFilterProvider.notifier).state = (status: '', search: filter.search),
            )
          else if (!async.loading && async.error == null && async.clients.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l10n.clientsTotal(async.total), style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w700)),
              ),
            ),
          Expanded(
            child: AsyncValueView(
              loading: async.loading,
              error: async.error,
              data: async.clients.isEmpty && (async.loading || async.error != null) ? null : async,
              onRetry: () => ref.invalidate(clientListProvider),
              builder: (data) {
                final clients = data.clients;

                if (clients.isEmpty) {
                  return Center(child: Text(l10n.clientsEmpty, style: TextStyle(color: Colors.grey.shade600)));
                }

                return RefreshIndicator(
                  onRefresh: () => ref.read(clientListProvider.notifier).refresh(),
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: clients.length + (data.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      if (i >= clients.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: MatchmakerTheme.plum)),
                        );
                      }

                      final c = clients[i];
                      final unread = c['unread_message_count'] as int? ?? 0;
                      // Owner, 24 Dec 2026: the whole card takes the lead's
                      // status colour, with the next call and a one-tap update.
                      return LeadCard(
                        client: c,
                        leading: GenderBadge(gender: c['gender'] as String?),
                        extraTrailing: unread > 0
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: MatchmakerTheme.plum, borderRadius: BorderRadius.circular(10)),
                                child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              )
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    );
  }
}

// Lets the counselor tell cards apart at a glance in a long list, same
// purpose as the Profile # shown right next to it — gender alone, not a
// photo (matchmaker browse/clients views never show identity-revealing
// fields).
class GenderBadge extends StatelessWidget {
  final String? gender;
  const GenderBadge({super.key, required this.gender});

  @override
  Widget build(BuildContext context) {
    final isMale = gender == 'male';
    final isFemale = gender == 'female';
    final color = isMale ? Colors.blue.shade600 : (isFemale ? MatchmakerTheme.plum : Colors.grey.shade400);
    final icon = isMale ? Icons.male : (isFemale ? Icons.female : Icons.person_outline);

    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.15),
      child: Icon(icon, color: color),
    );
  }
}

class _MetricBanner extends StatelessWidget {
  final Map<String, dynamic> filter;
  final int total;
  final VoidCallback onClear;
  const _MetricBanner({required this.filter, required this.total, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(color: MatchmakerTheme.plum.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: MatchmakerTheme.plum.withValues(alpha: 0.3))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${filter['label'] ?? ''} · ${filter['range_label'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, color: MatchmakerTheme.plum)),
                Text(l10n.clientsTotal(total), style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(l10n.clientsMetricNote, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
              ],
            ),
          ),
          IconButton(tooltip: l10n.clientsClearFilter, icon: const Icon(Icons.close_rounded), onPressed: onClear),
        ],
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final int? count;
  final String value;
  final String selected;
  final ValueChanged<String> onSelect;

  const _StatusFilterChip({required this.label, this.count, required this.value, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(count == null ? label : '$label  $count'),
        selected: isSelected,
        selectedColor: StatusChip.filterStatuses.contains(value) ? StatusChip.leadStatusColor(value) : MatchmakerTheme.plum,
        labelStyle: TextStyle(color: isSelected ? Colors.white : null, fontWeight: FontWeight.w600),
        onSelected: (_) => onSelect(value),
      ),
    );
  }
}
