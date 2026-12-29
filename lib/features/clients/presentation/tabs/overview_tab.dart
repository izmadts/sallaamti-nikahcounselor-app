import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/data/enum_repository.dart';
import '../../../../core/theme/matchmaker_theme.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/input/smart_input.dart';
import '../../../../shared/widgets/first_visit_coach.dart';
import '../../../../shared/widgets/set_login_password_flow.dart';
import '../../../../shared/widgets/phone_actions.dart';
import '../../../../shared/widgets/picker_field.dart';
import '../../../../shared/widgets/journey_road.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/widgets/lead_facts.dart';
import '../../../../shared/widgets/verification_status.dart';
import '../lead_follow_up.dart';
import '../../state/client_detail_provider.dart';
import '../client_list_screen.dart';

class OverviewTab extends ConsumerStatefulWidget {
  final int leadId;
  final Map<String, dynamic> client;
  const OverviewTab({super.key, required this.leadId, required this.client});

  @override
  ConsumerState<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends ConsumerState<OverviewTab> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _notesController;
  String? _source;
  String? _gender;
  bool _saving = false;
  String? _error;

  // Owner, 25 Dec 2026: the details the office entered (name, phone, email,
  // source, gender) can't be changed by a counselor; an empty one can be
  // filled. The server lists them in locked_fields and refuses changes.
  Set<String> get _locked => {for (final f in (widget.client['locked_fields'] as List? ?? const [])) f.toString()};
  bool _isLocked(String field) => _locked.contains(field);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client['name'] as String? ?? '');
    _phoneController = TextEditingController(text: widget.client['phone'] as String? ?? '');
    _emailController = TextEditingController(text: widget.client['email'] as String? ?? '');
    _notesController = TextEditingController(text: widget.client['notes'] as String? ?? '');
    _source = widget.client['source'] as String?;
    _gender = widget.client['gender'] as String?;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final phone = _phoneController.text.trim();
      await ref.read(clientRepositoryProvider).update(widget.leadId, {
        'name': _nameController.text.trim(),
        if (!_isLocked('gender')) 'gender': _gender,
        if (!_isLocked('phone')) 'phone': phone.isEmpty ? null : (normalizePhone(phone) ?? phone),
        if (!_isLocked('email')) 'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        'source': _source,
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      });
      ref.invalidate(clientDetailProvider(widget.leadId));
      ref.invalidate(clientListProvider);
      // Same gap as RequirementsTab — a save that ends in silence looks
      // identical to one that silently did nothing.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.clientSaved)));
      }
    } on ApiException catch (e) {
      setState(() => _error = e.displayMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openSetPasswordDialog() => showSetLoginPasswordFlow(context, ref, widget.leadId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final enumsAsync = ref.watch(enumsProvider);
    final isConverted = widget.client['is_converted'] as bool? ?? false;
    final verification = VerificationState.of(widget.client);
    final requirement = widget.client['requirement'] as Map?;
    final requirementCount = (requirement?['items'] as List?)?.length ?? 0;
    final packageId = widget.client['nikah_package_id'];
    final packageName = widget.client['package_name'] as String?;
    final packagePaymentStatus = widget.client['package_payment_status'] as String?;
    final packageRejectionReason = widget.client['package_payment_rejection_reason'] as String?;
    final memberHasAccount = widget.client['member_has_account'] as bool? ?? false;
    final memberAppLastSeenAt = widget.client['member_app_last_seen_at'] as String?;

    return AsyncValueView(
      loading: enumsAsync.isLoading,
      error: enumsAsync.error,
      data: enumsAsync.value,
      builder: (enums) => CoachTrigger(
        tourKey: 'client_page',
        texts: (l10n) => [l10n.coachRoad, l10n.coachBanner],
        builder: (context, keys) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InlineErrorBanner(message: _error),
              // The admin's lead facts (29 Dec 2026).
              if (widget.client['facts'] is Map)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(padding: const EdgeInsets.all(12), child: LeadFacts(client: widget.client, full: true)),
                ),
              if ((widget.client['phone'] as String?)?.isNotEmpty ?? false)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PhoneActions(
                    phone: widget.client['phone'] as String,
                    large: true,
                    display: widget.client['phone_display'] as String?,
                    onContact: (action) => logLeadContact(ref, widget.client, action),
                  ),
                ),
              // Owner, 24 Dec 2026: status + next call up front, changed in
              // one tap, in the status colour.
              _LeadStatusCard(client: widget.client),
              const SizedBox(height: 16),
              // Owner (28 Nov 2026): the coloured state card leads the page —
              // register, wait for customer service to verify, then work.
              KeyedSubtree(key: keys[0], child: JourneyRoad(client: widget.client)),
              KeyedSubtree(key: keys[1], child: VerificationBanner(leadId: widget.leadId, client: widget.client)),
              if (isConverted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit_note_rounded),
                    label: Text(l10n.viewProfile),
                    onPressed: () => context.push('/clients/${widget.leadId}/profile'),
                  ),
                ),
              if (widget.client['share_text'] is String) ...[
                _ShareProfileCard(text: widget.client['share_text'] as String),
                const SizedBox(height: 16),
              ],
              _RequirementsCard(leadId: widget.leadId, filledCount: requirementCount),
              const SizedBox(height: 16),
              // Packages are the counselor's whole job now — offered once
              // customer service has verified the client.
              if (verification.canWork)
                _PackageStatusCard(
                  leadId: widget.leadId,
                  packageId: packageId,
                  packageName: packageName,
                  paymentStatus: packagePaymentStatus,
                  rejectionReason: packageRejectionReason,
                ),
              // Answers "is this client even reachable in the member app,
              // or am I only ever going to reach them on WhatsApp?" — only
              // meaningful once an account exists at all.
              if (memberHasAccount) _AppActivityCard(lastSeenAt: memberAppLastSeenAt),
              if (memberHasAccount) const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: ExpansionTile(
                  leading: const Icon(Icons.badge_rounded),
                  title: Text(l10n.clientDetailsSection, style: const TextStyle(fontWeight: FontWeight.w700)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
              if (_locked.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
                  child: Text('🔒 ${l10n.clientDetailsLocked}', style: TextStyle(color: Colors.orange.shade900, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              TextFormField(
                controller: _nameController,
                readOnly: _isLocked('name'),
                decoration: InputDecoration(
                  labelText: l10n.clientNameLabel,
                  suffixIcon: _isLocked('name') ? const Icon(Icons.lock_rounded, size: 18) : null,
                  filled: _isLocked('name'),
                  fillColor: Colors.grey.shade100,
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.errorGeneric : null,
              ),
              const SizedBox(height: 12),
              // Was collected at client creation but never shown/editable
              // here — also what Browse's pick-mode now defaults its
              // gender filter against (opposite gender), so a client with
              // no gender recorded gets no automatic narrowing there either.
              if (_isLocked('gender'))
                _LockedField(label: l10n.clientGenderLabel, value: _gender == 'male' ? l10n.genderMale : l10n.genderFemale)
              else
                PickerField(
                  label: l10n.clientGenderLabel,
                  value: _gender,
                  options: {'male': l10n.genderMale, 'female': l10n.genderFemale},
                  onChanged: (v) => setState(() => _gender = v),
                ),
              const SizedBox(height: 12),
              if (_isLocked('phone'))
                _LockedField(label: l10n.clientPhoneLabel, value: widget.client['phone_display'] as String? ?? '')
              else
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(labelText: l10n.clientPhoneLabel, helperText: l10n.phoneFormatHint),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [PhoneInputFormatter()],
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (v) => (v == null || v.trim().isEmpty || normalizePhone(v) != null) ? null : l10n.phoneInvalidMessage,
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                readOnly: _isLocked('email'),
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.clientEmailLabel,
                  suffixIcon: _isLocked('email') ? const Icon(Icons.lock_rounded, size: 18) : null,
                  filled: _isLocked('email'),
                  fillColor: Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 12),
              if (_isLocked('source'))
                _LockedField(label: l10n.clientSourceLabel, value: enums.leadSources[_source] ?? _source ?? '')
              else
                PickerField(label: l10n.clientSourceLabel, value: _source, options: enums.leadSources, onChanged: (v) => setState(() => _source = v)),
              const SizedBox(height: 12),
              // The office's notes stay; a counselor adds after them (server rule, 25 Dec 2026).
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: l10n.clientNotesLabel,
                  helperText: _locked.isNotEmpty && ((widget.client['notes'] as String?)?.trim().isNotEmpty ?? false) ? l10n.notesAppendOnly : null,
                  helperMaxLines: 2,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(l10n.clientSave),
              ),
                  ],
                ),
              ),
              // Representative's clients arrive ready (login included) —
              // owner, 28 Nov 2026 — so only the counselor's own clients
              // get the set-password option here.
              if (isConverted && (widget.client['is_own_client'] as bool? ?? true)) ...[
                const Divider(height: 40),
                Text(l10n.loginPasswordTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(l10n.loginPasswordExplain, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: Icon(Icons.password, color: MatchmakerTheme.plum),
                  label: Text(l10n.loginPasswordSet),
                  onPressed: _openSetPasswordDialog,
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

// Matchmaking package was never shown anywhere on a client's own page
// before this — a counselor had no way to see, let alone set, which
// package (if any) a client was on, or whether a submitted payment was
// still awaiting admin review.
class _PackageStatusCard extends StatelessWidget {
  final int leadId;
  final dynamic packageId;
  final String? packageName;
  final String? paymentStatus;
  final String? rejectionReason;

  const _PackageStatusCard({
    required this.leadId,
    required this.packageId,
    required this.packageName,
    required this.paymentStatus,
    required this.rejectionReason,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, color, title, subtitle) = switch ((packageId, paymentStatus)) {
      (final id, _) when id != null => (
          Icons.workspace_premium,
          Colors.green,
          packageName ?? l10n.pkgActive,
          l10n.pkgActive,
        ),
      (_, 'submitted') => (Icons.hourglass_top, Colors.amber, l10n.pkgUnderReview, l10n.pkgUnderReviewSub),
      (_, 'rejected') => (Icons.error_outline, Colors.red, l10n.pkgRejected, rejectionReason ?? l10n.pkgRejectedSub),
      _ => (Icons.add_shopping_cart, MatchmakerTheme.plum, l10n.pkgNone, l10n.pkgNoneSub),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: color.withValues(alpha: 0.9))),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                ],
              ),
            ),
            if (packageId == null && paymentStatus != 'submitted')
              ElevatedButton(
                // The app theme makes buttons full width; inside this row that
                // squeezed the text into a one-letter column (2 Dec 2026).
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
                onPressed: () => context.push('/clients/$leadId/package-payment'),
                child: Text(paymentStatus == 'rejected' ? l10n.pkgRetry : l10n.pkgSelect),
              ),
          ],
        ),
      ),
    );
  }
}

// A null lastSeenAt means the client has a member account but no
// device-token row for it — never opened the app (or logged out, which
// deletes the row — see SallaamtiFlutterApp's unregisterThisDevice()).
// Either way: don't count on in-app messaging reaching them right now.
class _AppActivityCard extends StatelessWidget {
  final String? lastSeenAt;
  const _AppActivityCard({required this.lastSeenAt});

  @override
  Widget build(BuildContext context) {
    final lastSeen = lastSeenAt != null ? DateTime.tryParse(lastSeenAt!) : null;

    final l10n = AppLocalizations.of(context)!;
    final (icon, color, title, subtitle) = lastSeen == null
        ? (Icons.phonelink_erase, Colors.grey, l10n.appInactiveTitle, l10n.appInactiveSub)
        : (Icons.phone_iphone, Colors.green, l10n.appActiveTitle, l10n.appActiveSub(_timeAgo(l10n, lastSeen)));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: color.withValues(alpha: 0.9))),
                Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(AppLocalizations l10n, DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime.toLocal());
    if (diff.inMinutes < 60) return l10n.agoMinutes(diff.inMinutes);
    if (diff.inHours < 24) return l10n.agoHours(diff.inHours);
    if (diff.inDays < 7) return l10n.agoDays(diff.inDays);
    return DateFormat('d MMM yyyy').format(dateTime.toLocal());
  }
}

// "Rishte ki pasand" — opens the requirements screen. Shows at a glance
// whether anything has been captured yet (it drives the Shortlist filters).
class _RequirementsCard extends StatelessWidget {
  final int leadId;
  final int filledCount;
  const _RequirementsCard({required this.leadId, required this.filledCount});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = filledCount > 0;
    final color = done ? Colors.green.shade700 : Colors.orange.shade800;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(done ? Icons.checklist_rounded : Icons.edit_note_rounded, color: color),
        ),
        title: Text(l10n.requirementsScreenTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        subtitle: Text(done ? l10n.reqFilledCount(filledCount) : l10n.reqNotFilled),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push('/clients/$leadId/requirements'),
      ),
    );
  }
}

// Owner (2 Dec 2026): send the client's profile (with its profile number) to
// the other family on WhatsApp, or copy it. The text comes from the server:
// no name, phone or photo, plus the counselor's own contact.
class _ShareProfileCard extends StatelessWidget {
  final String text;
  const _ShareProfileCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.shareProfileTitle, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B5E20))),
          const SizedBox(height: 2),
          Text(l10n.shareProfileSub, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(l10n.shareProfileWhatsapp),
                  onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l10n.shareProfileCopy),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.shareProfileCopied)));
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LeadStatusCard extends ConsumerWidget {
  final Map<String, dynamic> client;
  const _LeadStatusCard({required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final status = client['status'] as String? ?? 'new';
    final shown = StatusChip.shownStatus(client); // Late after 24 hours as New
    final color = StatusChip.leadStatusColor(shown);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: 0.10), Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.leadStatusCardTitle, style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey.shade800)),
              const Spacer(),
              StatusChip.filledLeadStatus(shown, l10n),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FollowUpBadge(client: client),
              if (!StatusChip.noFollowUpStatuses.contains(status)) FollowUpCountText(client: client),
            ],
          ),
          CloseRequestNote(client: client),
          if (status != 'verified') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(l10n.quickUpdateButton, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                onPressed: () => showLeadQuickUpdate(context, ref, client),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// A detail the office entered: shown, not editable (owner, 25 Dec 2026).
class _LockedField extends StatelessWidget {
  final String label;
  final String value;
  const _LockedField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.lock_rounded, size: 18), filled: true, fillColor: Colors.grey.shade100),
      child: Text(value, style: TextStyle(color: Colors.grey.shade800)),
    );
  }
}
