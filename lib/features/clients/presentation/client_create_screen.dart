import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/input/smart_input.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/enum_repository.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/picker_field.dart';
import '../../../shared/widgets/step_help.dart';
import '../../guide/domain/step_help_content.dart';
import 'client_list_screen.dart';

// Simplified for low-literacy counselors (owner-approved plan, phase 3,
// 28 Nov 2026): name and phone, then big tap targets for gender and source
// instead of dropdowns; email, "looking for" and notes fold away under
// "More details". Same fields and API call as before.
class ClientCreateScreen extends ConsumerStatefulWidget {
  // Owner, 29 Dec 2026: "New Nikah Profile" = this form, then straight into
  // the profile wizard (/clients/:id/profile) for the new client.
  final bool forProfile;
  const ClientCreateScreen({super.key, this.forProfile = false});

  @override
  ConsumerState<ClientCreateScreen> createState() => _ClientCreateScreenState();
}

class _ClientCreateScreenState extends ConsumerState<ClientCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  String? _gender;
  String? _lookingFor;
  String _source = 'manual';
  bool _submitting = false;
  String? _error;
  // The number belongs to someone else's closed lead: a reopen request went
  // to the admin (28 Dec 2026), so offer the list of my requests.
  bool _reopenRequested = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final data = await ref.read(clientRepositoryProvider).create({
        'name': _nameController.text.trim(),
        'gender': _gender,
        'phone': _phoneController.text.trim().isEmpty ? null : (normalizePhone(_phoneController.text) ?? _phoneController.text.trim()),
        'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        'looking_for': _lookingFor,
        'source': _source,
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      });
      ref.invalidate(clientListProvider);
      if (!mounted) return;
      final client = Map<String, dynamic>.from(data['client'] as Map);
      context.pushReplacement(widget.forProfile ? '/clients/${client['id']}/profile' : '/clients/${client['id']}');
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.displayMessage;
          _reopenRequested = e.fieldErrors.containsKey('reopen_requested');
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // Local labels + icons for the sources counselors actually use; anything
  // else the server sends keeps the server's own label.
  (String, IconData) _sourceLook(AppLocalizations l10n, String key, String serverLabel) => switch (key) {
        'whatsapp' => (l10n.srcWhatsapp, Icons.chat_rounded),
        'facebook' => (l10n.srcFacebook, Icons.facebook_rounded),
        'instagram' => (l10n.srcInstagram, Icons.camera_alt_rounded),
        'referral' => (l10n.srcReferral, Icons.group_rounded),
        'website' => (l10n.srcWebsite, Icons.language_rounded),
        'phone' || 'phone_call' || 'call' => (l10n.srcPhone, Icons.call_rounded),
        'walk_in' => (l10n.srcWalkIn, Icons.directions_walk_rounded),
        'manual' => (l10n.srcManual, Icons.edit_rounded),
        _ => (serverLabel, Icons.label_rounded),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final enumsAsync = ref.watch(enumsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.forProfile ? '💍 ${l10n.newNikahProfile}' : l10n.clientsAddNew),
        actions: const [StepHelpButton(step: HelpStep.addClient)],
      ),
      body: AsyncValueView(
        loading: enumsAsync.isLoading,
        error: enumsAsync.error,
        data: enumsAsync.value,
        onRetry: () => ref.invalidate(enumsProvider),
        builder: (enums) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InlineErrorBanner(message: _error),
                if (widget.forProfile)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFBE185D).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                    child: Text(l10n.newNikahProfileSteps, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                if (_error != null && _reopenRequested)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
                      onPressed: () => context.push('/reopen-requests'),
                      icon: const Icon(Icons.lock_open_rounded, size: 18),
                      label: Text(l10n.reopenRequestsTitle),
                    ),
                  ),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(labelText: l10n.clientNameLabel, prefixIcon: const Icon(Icons.person_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l10n.createNameRequired : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  style: const TextStyle(fontSize: 18, letterSpacing: 1),
                  decoration: InputDecoration(labelText: l10n.clientPhoneLabel, hintText: '03XX XXXXXXX', helperText: l10n.phoneFormatHint, prefixIcon: const Icon(Icons.call_rounded)),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [PhoneInputFormatter()],
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (v) => (v == null || v.trim().isEmpty || normalizePhone(v) != null) ? null : l10n.phoneInvalidMessage,
                ),
                const SizedBox(height: 20),
                Text(l10n.clientGenderLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _BigChoice(
                        icon: Icons.male_rounded,
                        label: l10n.genderMale,
                        color: Colors.blue.shade700,
                        selected: _gender == 'male',
                        onTap: () => setState(() => _gender = 'male'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BigChoice(
                        icon: Icons.female_rounded,
                        label: l10n.genderFemale,
                        color: MatchmakerTheme.plum,
                        selected: _gender == 'female',
                        onTap: () => setState(() => _gender = 'female'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(l10n.createWhereFrom, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in enums.leadSources.entries)
                      Builder(builder: (context) {
                        final (label, icon) = _sourceLook(l10n, entry.key, entry.value);
                        final selected = _source == entry.key;
                        return ChoiceChip(
                          avatar: Icon(icon, size: 20, color: selected ? Colors.white : MatchmakerTheme.plum),
                          label: Text(label),
                          labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: selected ? Colors.white : null),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                          selected: selected,
                          selectedColor: MatchmakerTheme.plum,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _source = entry.key),
                        );
                      }),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: ExpansionTile(
                    leading: const Icon(Icons.more_horiz_rounded),
                    title: Text(l10n.createMoreDetails, style: const TextStyle(fontWeight: FontWeight.w700)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(labelText: l10n.clientEmailLabel),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      PickerField(
                        label: l10n.clientLookingForLabel,
                        value: _lookingFor,
                        options: enums.lookingFor,
                        onChanged: (v) => setState(() => _lookingFor = v),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(labelText: l10n.clientNotesLabel),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_rounded),
                    style: ElevatedButton.styleFrom(textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    onPressed: _submitting ? null : _submit,
                    label: _submitting
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(widget.forProfile ? l10n.newNikahProfileNext : l10n.clientSave),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BigChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _BigChoice({required this.icon, required this.label, required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 92,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: color, width: 2)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 38, color: selected ? Colors.white : color),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: selected ? Colors.white : color)),
            ],
          ),
        ),
      ),
    );
  }
}
