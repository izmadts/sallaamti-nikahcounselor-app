import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/input/smart_input.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/support/height_label.dart';
import '../../../core/support/representative_contact.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/picker_field.dart';
import '../../../shared/widgets/set_login_password_flow.dart';
import '../../../shared/widgets/step_help.dart';
import '../../../shared/widgets/verification_status.dart';
import '../../guide/domain/step_help_content.dart';
import '../../auth/state/auth_controller.dart';
import '../../clients/state/client_detail_provider.dart';
import '../data/client_profile_repository.dart';

final clientProfileRepositoryProvider = Provider((ref) => ClientProfileRepository(ref.watch(apiClientProvider)));

final clientProfileProvider = FutureProvider.family.autoDispose(
  (ref, int leadId) => ref.watch(clientProfileRepositoryProvider).show(leadId),
);

// One nikah wizard everywhere (owner decision, 12 Dec 2026): the website,
// the member app and this walk-in wizard all ask the same things in the
// same order — Basic → Deen & Education → Family & Guardian → About &
// Partner Preferences — then this app ends on its own Finish page (the
// client uploads photo/CNIC and pays later, from their own account).
// Polygamy and ethnicity are no longer asked anywhere (old data is kept).
const _prefAny = 'Any';

class WalkInWizardScreen extends ConsumerStatefulWidget {
  final int leadId;
  const WalkInWizardScreen({super.key, required this.leadId});

  @override
  ConsumerState<WalkInWizardScreen> createState() => _WalkInWizardScreenState();
}

class _WalkInWizardScreenState extends ConsumerState<WalkInWizardScreen> {
  final _pageController = PageController();
  int _page = 0;
  bool _submitting = false;
  String? _error;
  bool _hasProfile = false;

  // Gender already stored on the client's account: shown read-only (the
  // same rule as the member app — gender is never asked twice).
  String? _accountGender;

  // Captured from the FIRST successful store() response — that's the one
  // call that creates the account and returns a real temp password (see
  // ClientProfileController::store() on the backend). Shown once on the
  // wizard's Finish page.
  Map<String, dynamic>? _newCredentials;

  // Field state, populated once from the loaded profile / prefill.
  final _fields = <String, dynamic>{};

  bool _initialized = false;

  void _initFromData(Map<String, dynamic> data) {
    if (_initialized) return;
    _initialized = true;
    _hasProfile = data['has_profile'] as bool;

    if (_hasProfile) {
      final profile = Map<String, dynamic>.from(data['profile'] as Map);
      _fields.addAll({
        // DOB must always be read back: a counselor re-saving without
        // noticing could otherwise wipe a real stored date.
        'date_of_birth': profile['date_of_birth'],
        'city': profile['city'],
        'country': profile['country'],
        'marital_status': profile['marital_status'],
        'height': profile['height'],
        'gender': profile['gender'],
        'has_children': profile['has_children'],
        'children_count': profile['children_count'],
        'living_situation': profile['living_situation'],
        'sect': profile['sect'],
        'prayer_frequency': profile['prayer_frequency'],
        'hijab_or_beard': profile['hijab_or_beard'],
        'diet': profile['diet'],
        'smokes': profile['smokes'],
        'profession': profile['profession'],
        'guardian_name': profile['guardian_name'],
        'guardian_contact': profile['guardian_contact'],
        'guardian_relation': profile['guardian_relation'],
        'family_type': profile['family_type'],
        'about': profile['about'],
        'expectations': profile['expectations'],
        'pref_min_age': profile['pref_min_age']?.toString(),
        'pref_max_age': profile['pref_max_age']?.toString(),
      });
      _fields.removeWhere((key, value) => value == null);
      _accountGender = profile['gender'] as String?;

      // Education: a stored value that isn't one of the fixed levels shows
      // as "Other" with its real text kept.
      final education = profile['education'] as String?;
      if (education != null && education.isNotEmpty) {
        if (_educationOptions.contains(education)) {
          _fields['education'] = education;
        } else {
          _fields['education'] = 'Other';
          _fields['education_other'] = education;
        }
      }

      // Languages are stored as one "Urdu, Punjabi, Hindko" string.
      final language = profile['language'] as String?;
      if (language != null && language.trim().isNotEmpty) {
        final parts = language.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        _fields['languages'] = parts.where(_languageOptions.contains).toList();
        final others = parts.where((p) => !_languageOptions.contains(p)).toList();
        if (others.isNotEmpty) _fields['language_other'] = others.join(', ');
      }

      _fields['pref_sect'] = profile['pref_sect_any'] == true
          ? <String>[_prefAny]
          : _stringList(profile['pref_sect_list']);
      _fields['pref_marital_status'] = profile['pref_marital_status_any'] == true
          ? <String>[_prefAny]
          : _stringList(profile['pref_marital_status_list']);
    } else {
      final prefill = Map<String, dynamic>.from(data['prefill'] as Map);
      _fields['gender'] = prefill['gender'];
      if (prefill['email'] != null) _fields['identifier'] = prefill['email'];
      if (prefill['phone'] != null) _fields['identifier'] ??= prefill['phone'];
    }
    _fields['country'] ??= 'Pakistan';
  }

  static List<String> _stringList(dynamic raw) =>
      raw is List ? raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList() : <String>[];

  Future<bool> _saveStep(Map<String, dynamic> stepFields) async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    // Blank optional answers are left out rather than sent as "": the
    // backend makes a submitted guardian contact / expectations required,
    // and a walk-in counselor may not have them on the day.
    final payload = <String, dynamic>{...stepFields}
      ..removeWhere((key, value) => value == null || (value is String && value.trim().isEmpty));
    if (!_hasProfile) {
      payload['visibility'] = 'matchmaker_assisted';
    }

    try {
      final response = await ref.read(clientProfileRepositoryProvider).store(widget.leadId, payload);
      if (!_hasProfile && response['credentials'] != null) {
        _newCredentials = Map<String, dynamic>.from(response['credentials'] as Map);
      }
      _hasProfile = true;
      ref.invalidate(clientDetailProvider(widget.leadId));
      return true;
    } on ApiException catch (e) {
      setState(() => _error = e.displayMessage);
      return false;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _next() {
    if (_page < 4) {
      setState(() => _page++);
      _pageController.animateToPage(_page, duration: const Duration(milliseconds: 250), curve: Curves.ease);
    } else {
      if (mounted) context.pop();
    }
  }

  void _back() {
    if (_page > 0) {
      setState(() {
        _page--;
        _error = null;
      });
      _pageController.animateToPage(_page, duration: const Duration(milliseconds: 250), curve: Curves.ease);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(clientProfileProvider(widget.leadId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.walkInWizardTitle),
        actions: const [StepHelpButton(step: HelpStep.register)],
      ),
      // The Save & Continue button lives directly in `body`, not
      // `bottomNavigationBar` — Scaffold only insets that latter slot from
      // the system nav bar automatically, so without SafeArea here the
      // button sits underneath on-screen (3-button) navigation.
      body: SafeArea(
        child: AsyncValueView(
        loading: async.isLoading,
        error: async.error,
        data: async.valueOrNull,
        onRetry: () => ref.invalidate(clientProfileProvider(widget.leadId)),
        builder: (data) {
          _initFromData(data);
          return Column(
            children: [
              LinearProgressIndicator(value: (_page + 1) / 5, color: MatchmakerTheme.plum),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _BasicStep(fields: _fields, requireIdentifier: !_hasProfile, accountGender: _accountGender),
                    _DeenEducationStep(fields: _fields),
                    _FamilyGuardianStep(fields: _fields),
                    _AboutPrefsStep(fields: _fields),
                    _FinishStep(leadId: widget.leadId, newCredentials: _newCredentials),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                      ),
                    Row(
                      children: [
                        if (_page > 0)
                          Expanded(child: OutlinedButton(onPressed: _submitting ? null : _back, child: const Icon(Icons.arrow_back))),
                        if (_page > 0) const SizedBox(width: 8),
                        if (_page < 4)
                          Expanded(
                            flex: 3,
                            child: ElevatedButton(
                              onPressed: _submitting
                                  ? null
                                  : () async {
                                      final validationError = _validateStep(_page);
                                      if (validationError != null) {
                                        setState(() => _error = validationError);
                                        return;
                                      }
                                      final stepFields = _stepFieldsFor(_page);
                                      final ok = await _saveStep(stepFields);
                                      if (ok) _next();
                                    },
                              child: _submitting
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : Text(l10n.walkInSaveStep),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        ),
      ),
    );
  }

  // Any status but "never married" makes has_children and living_situation
  // required on the backend — but that rule only fires for keys actually
  // sent, so the app checks them itself.
  bool get _needsFamilyDetails {
    final status = _fields['marital_status'] as String?;
    return status != null && status != 'never_married';
  }

  bool _blank(String key) {
    final v = _fields[key];
    return v == null || (v is String && v.trim().isEmpty) || (v is List && v.isEmpty);
  }

  String? _validateStep(int page) {
    final l10n = AppLocalizations.of(context)!;
    switch (page) {
      case 0:
        if (_blank('gender') || _blank('date_of_birth') || _blank('marital_status') || _blank('city')) {
          return l10n.walkInNeedBasics;
        }
        if (_needsFamilyDetails) {
          if (_fields['has_children'] == null) return l10n.walkInNeedChildren;
          if (_fields['living_situation'] == null) return l10n.walkInNeedLivingSituation;
        }
        return null;
      case 1:
        if (_fields['education'] == 'Other' && _blank('education_other')) return l10n.walkInNeedEducationOther;
        return null;
      case 2:
        if (_blank('guardian_name') || _blank('guardian_relation')) return l10n.walkInNeedGuardian;
        return null;
      case 3:
        final minAge = int.tryParse((_fields['pref_min_age'] ?? '').toString().trim());
        final maxAge = int.tryParse((_fields['pref_max_age'] ?? '').toString().trim());
        if (minAge == null || maxAge == null || minAge < 18 || maxAge > 100 || maxAge < minAge) {
          return l10n.walkInNeedAgeRange;
        }
        if (_blank('pref_sect')) return l10n.walkInNeedPrefSect;
        if (_blank('pref_marital_status')) return l10n.walkInNeedPrefMarital;
        return null;
      default:
        return null;
    }
  }

  Map<String, dynamic> _stepFieldsFor(int page) {
    switch (page) {
      case 0:
        return {
          if (!_hasProfile) 'identifier': _fields['identifier'],
          if (_accountGender == null) 'gender': _fields['gender'],
          'date_of_birth': _fields['date_of_birth'],
          'height': _fields['height'],
          'marital_status': _fields['marital_status'],
          if (_needsFamilyDetails) 'has_children': _fields['has_children'],
          if (_needsFamilyDetails) 'living_situation': _fields['living_situation'],
          if (_needsFamilyDetails && _fields['has_children'] == true) 'children_count': _fields['children_count'],
          'country': _fields['country'],
          'city': _fields['city'],
        };
      case 1:
        return {
          'sect': _fields['sect'],
          'prayer_frequency': _fields['prayer_frequency'],
          'hijab_or_beard': _fields['hijab_or_beard'],
          'diet': _fields['diet'],
          'smokes': _fields['smokes'],
          'education': _fields['education'],
          if (_fields['education'] == 'Other') 'education_other': _fields['education_other'],
          'profession': _fields['profession'],
        };
      case 2:
        final languages = (_fields['languages'] as List?)?.cast<String>() ?? const <String>[];
        final languageOther = (_fields['language_other'] as String?)?.trim() ?? '';
        return {
          'guardian_name': _fields['guardian_name'],
          'guardian_contact': _fields['guardian_contact'],
          'guardian_relation': _fields['guardian_relation'],
          'family_type': _fields['family_type'],
          // Sent only when something was picked, so an untouched box never
          // wipes the stored languages.
          if (languages.isNotEmpty || languageOther.isNotEmpty) 'languages': languages,
          if (languageOther.isNotEmpty) 'language_other': languageOther,
        };
      case 3:
        return {
          'about': _fields['about'],
          'expectations': _fields['expectations'],
          'pref_min_age': _fields['pref_min_age'],
          'pref_max_age': _fields['pref_max_age'],
          'pref_sect': _fields['pref_sect'],
          'pref_marital_status': _fields['pref_marital_status'],
        };
      default:
        return {};
    }
  }
}

class _StepScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _StepScaffold({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// Values match App\Support\NikahOptions on the backend.
const _maritalStatusValues = ['never_married', 'divorced', 'khula', 'widowed', 'separated', 'married'];

Map<String, String> _maritalStatusOptions(AppLocalizations l10n) => {
      'never_married': 'Never Married',
      'divorced': 'Divorced',
      'khula': l10n.walkInMaritalKhula,
      'widowed': 'Widowed',
      'separated': 'Separated',
      'married': 'Married',
    };

const _sectOptions = ['Sunni', 'Shia', 'Ahle Hadith', 'Deobandi', 'Other'];

const _educationOptions = ['Matric / O-Levels', 'Intermediate / A-Levels', "Bachelor's", "Master's", 'MPhil / MS', 'PhD', 'Madrassah / Islamic Education', 'N/A', 'Other'];

const _guardianRelationOptions = ['Self', 'Father', 'Mother', 'Brother', 'Sister', 'Uncle', 'Aunt', 'Grandfather', 'Grandmother', 'Other'];

const _familyTypeOptions = ['Elite', 'High Class', 'Middle', 'Lower Middle', 'Other'];

const _languageOptions = ['Urdu', 'English', 'Punjabi', 'Pashto', 'Sindhi', 'Saraiki', 'Balochi'];

const _livingSituations = {
  'alone': 'Alone',
  'with_mother': 'With Mother',
  'with_father': 'With Father',
  'with_maternal_grandparents': 'With Maternal Grandparents',
  'with_paternal_grandparents': 'With Paternal Grandparents',
  'with_children': 'With Their Own Children',
  'other': 'Other',
};

// Heights 4'0" to 7'0", stored as 5'9" and shown as "5 ft 9 in".
List<String> _heightValues() {
  final options = <String>[];
  for (var ft = 4; ft <= 7; ft++) {
    for (var inch = 0; inch <= 11; inch++) {
      if (ft == 7 && inch > 0) break;
      options.add('$ft\'$inch"');
    }
  }
  return options;
}

Map<String, String> _identityOptions(List<String> values) => {for (final v in values) v: v};

// A stored value that isn't one of the fixed options shows as "Other" with
// its real text kept, rather than silently resetting the field.
String? _dropdownValueFor(String? raw, List<String> knownOptions) {
  if (raw == null || raw.isEmpty) return null;
  return knownOptions.contains(raw) ? raw : 'Other';
}

class _BasicStep extends StatefulWidget {
  final Map<String, dynamic> fields;
  final bool requireIdentifier;
  final String? accountGender;
  const _BasicStep({required this.fields, required this.requireIdentifier, required this.accountGender});

  @override
  State<_BasicStep> createState() => _BasicStepState();
}

class _BasicStepState extends State<_BasicStep> {
  late final _heightOtherController = TextEditingController(text: widget.fields['height'] as String?);
  late final _childrenCountController = TextEditingController(text: widget.fields['children_count']?.toString());
  late final _countryController = TextEditingController(text: widget.fields['country'] as String?);

  @override
  void dispose() {
    _heightOtherController.dispose();
    _childrenCountController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fields = widget.fields;
    final maritalStatus = fields['marital_status'] as String?;
    final needsFamilyDetails = maritalStatus != null && maritalStatus != 'never_married';
    final hasChildren = fields['has_children'] as bool?;
    final heights = _heightValues();
    final heightValue = _dropdownValueFor(fields['height'] as String?, heights);
    final accountGender = widget.accountGender;

    return _StepScaffold(
      title: l10n.walkInStepBasic,
      children: [
        if (widget.requireIdentifier) ...[
          TextFormField(
            initialValue: fields['identifier'] as String?,
            decoration: InputDecoration(labelText: l10n.walkInIdentifierLabel),
            onChanged: (v) => fields['identifier'] = v,
          ),
          const SizedBox(height: 12),
        ],
        if (accountGender != null)
          InputDecorator(
            decoration: InputDecoration(labelText: l10n.clientGenderLabel, helperText: l10n.walkInGenderFromAccount),
            child: Text(accountGender == 'female' ? 'Female' : 'Male'),
          )
        else
          PickerField(
            label: l10n.clientGenderLabel,
            required: true,
            value: fields['gender'] as String?,
            options: const {'male': 'Male', 'female': 'Female'},
            onChanged: (v) => setState(() => fields['gender'] = v),
          ),
        const SizedBox(height: 12),
        _DatePickerField(
          label: '${l10n.walkInDateOfBirthLabel} *',
          value: fields['date_of_birth'] as String?,
          onChanged: (v) => setState(() => fields['date_of_birth'] = v),
        ),
        const SizedBox(height: 12),
        PickerField(
          label: 'Height',
          value: heightValue,
          options: {for (final h in heights) h: heightLabel(l10n, h), 'Other': 'Other'},
          onChanged: (v) => setState(() => fields['height'] = v == 'Other' ? _heightOtherController.text.trim() : v),
        ),
        if (heightValue == 'Other') ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _heightOtherController,
            decoration: const InputDecoration(labelText: 'Enter height'),
            onChanged: (v) => fields['height'] = v,
          ),
        ],
        const SizedBox(height: 12),
        PickerField(
          label: 'Marital Status',
          required: true,
          value: _maritalStatusValues.contains(maritalStatus) ? maritalStatus : null,
          options: _maritalStatusOptions(l10n),
          onChanged: (v) => setState(() => fields['marital_status'] = v),
        ),
        if (needsFamilyDetails) ...[
          const SizedBox(height: 12),
          PickerField(
            label: 'Do They Have Children?',
            required: true,
            value: hasChildren == null ? null : (hasChildren ? 'yes' : 'no'),
            options: const {'yes': 'Yes', 'no': 'No'},
            onChanged: (v) => setState(() => fields['has_children'] = v == 'yes'),
          ),
          if (hasChildren == true) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _childrenCountController,
              decoration: const InputDecoration(labelText: 'Number of Children'),
              keyboardType: TextInputType.number,
              inputFormatters: wholeNumberFormatters(maxDigits: 2),
              onChanged: (v) => fields['children_count'] = v,
            ),
          ],
          const SizedBox(height: 12),
          PickerField(
            label: 'Who Do They Currently Live With?',
            required: true,
            value: fields['living_situation'] as String?,
            options: _livingSituations,
            onChanged: (v) => setState(() => fields['living_situation'] = v),
          ),
        ],
        const SizedBox(height: 12),
        TextFormField(
          controller: _countryController,
          decoration: const InputDecoration(labelText: 'Country'),
          onChanged: (v) => fields['country'] = v,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: fields['city'] as String?,
          decoration: InputDecoration(labelText: '${l10n.walkInCityLabel} *'),
          onChanged: (v) => fields['city'] = v,
        ),
      ],
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String> onChanged;

  const _DatePickerField({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        // Opens on the stored date when there is one, not "25 years ago".
        final existing = value != null ? DateTime.tryParse(value!) : null;
        // Owner 24 Dec 2026: day / month / year scroll wheels.
        final picked = await pickDateOfBirthWheel(
          context,
          initial: existing,
          minAge: 18,
          maxAge: 100,
          title: label,
          doneLabel: AppLocalizations.of(context)!.pickerDone,
        );
        if (picked != null) {
          onChanged('${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(value ?? ''),
      ),
    );
  }
}

class _DeenEducationStep extends StatefulWidget {
  final Map<String, dynamic> fields;
  const _DeenEducationStep({required this.fields});

  @override
  State<_DeenEducationStep> createState() => _DeenEducationStepState();
}

class _DeenEducationStepState extends State<_DeenEducationStep> {
  static const _prayer = {'always': 'Always', 'usually': 'Usually', 'sometimes': 'Sometimes', 'rarely': 'Rarely'};
  static const _hijabBeard = {'yes': 'Yes', 'no': 'No', 'sometimes': 'Sometimes'};
  static const _diet = {'halal_only': 'Halal Only', 'halal_mostly': 'Mostly Halal', 'no_restriction': 'No Restriction'};
  static const _smokes = {'no': 'No', 'occasionally': 'Occasionally', 'yes': 'Yes'};

  late final _educationOtherController = TextEditingController(text: widget.fields['education_other'] as String?);

  @override
  void dispose() {
    _educationOtherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fields = widget.fields;
    final education = fields['education'] as String?;
    final educationLabels = {for (final e in _educationOptions) e: e == 'N/A' ? l10n.walkInEducationNA : e};

    return _StepScaffold(
      title: l10n.walkInStepDeenEducation,
      children: [
        PickerField(label: 'Sect', value: fields['sect'] as String?, options: _identityOptions(_sectOptions), onChanged: (v) => setState(() => fields['sect'] = v)),
        const SizedBox(height: 12),
        PickerField(label: 'Prayer Frequency', value: fields['prayer_frequency'] as String?, options: _prayer, onChanged: (v) => setState(() => fields['prayer_frequency'] = v)),
        const SizedBox(height: 12),
        PickerField(label: 'Hijab / Beard', value: fields['hijab_or_beard'] as String?, options: _hijabBeard, onChanged: (v) => setState(() => fields['hijab_or_beard'] = v)),
        const SizedBox(height: 12),
        PickerField(label: 'Diet', value: fields['diet'] as String?, options: _diet, onChanged: (v) => setState(() => fields['diet'] = v)),
        const SizedBox(height: 12),
        PickerField(label: 'Smokes', value: fields['smokes'] as String?, options: _smokes, onChanged: (v) => setState(() => fields['smokes'] = v)),
        const SizedBox(height: 12),
        PickerField(
          label: 'Education',
          value: _educationOptions.contains(education) ? education : null,
          options: educationLabels,
          onChanged: (v) => setState(() => fields['education'] = v),
        ),
        if (education == 'Other') ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _educationOtherController,
            decoration: InputDecoration(labelText: l10n.walkInEducationOtherHint),
            onChanged: (v) => fields['education_other'] = v,
          ),
        ],
        const SizedBox(height: 12),
        TextFormField(initialValue: fields['profession'] as String?, decoration: const InputDecoration(labelText: 'Profession'), onChanged: (v) => fields['profession'] = v),
      ],
    );
  }
}

class _FamilyGuardianStep extends StatefulWidget {
  final Map<String, dynamic> fields;
  const _FamilyGuardianStep({required this.fields});

  @override
  State<_FamilyGuardianStep> createState() => _FamilyGuardianStepState();
}

class _FamilyGuardianStepState extends State<_FamilyGuardianStep> {
  late final _guardianRelationOtherController = TextEditingController(text: widget.fields['guardian_relation'] as String?);
  late final _familyTypeOtherController = TextEditingController(text: widget.fields['family_type'] as String?);
  late final _languageOtherController = TextEditingController(text: widget.fields['language_other'] as String?);

  @override
  void dispose() {
    _guardianRelationOtherController.dispose();
    _familyTypeOtherController.dispose();
    _languageOtherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fields = widget.fields;
    final relationValue = _dropdownValueFor(fields['guardian_relation'] as String?, _guardianRelationOptions);
    final familyTypeValue = _dropdownValueFor(fields['family_type'] as String?, _familyTypeOptions);
    final languages = ((fields['languages'] as List?)?.cast<String>() ?? <String>[]).toSet();

    return _StepScaffold(
      title: l10n.walkInStepFamilyGuardian,
      children: [
        TextFormField(
          initialValue: fields['guardian_name'] as String?,
          decoration: InputDecoration(labelText: '${l10n.walkInGuardianNameLabel} *'),
          onChanged: (v) => fields['guardian_name'] = v,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: fields['guardian_contact'] as String?,
          decoration: InputDecoration(labelText: l10n.walkInGuardianContactLabel, helperText: l10n.phoneFormatHint),
          keyboardType: TextInputType.phone,
          inputFormatters: [PhoneInputFormatter()],
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (v) => (v == null || v.trim().isEmpty || normalizePhone(v) != null) ? null : l10n.phoneInvalidMessage,
          onChanged: (v) => fields['guardian_contact'] = normalizePhone(v) ?? v,
        ),
        const SizedBox(height: 12),
        PickerField(
          label: l10n.walkInGuardianRelationLabel,
          required: true,
          value: relationValue,
          options: _identityOptions(_guardianRelationOptions),
          onChanged: (v) => setState(() => fields['guardian_relation'] = v == 'Other' ? _guardianRelationOtherController.text.trim() : v),
        ),
        if (relationValue == 'Other') ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _guardianRelationOtherController,
            decoration: const InputDecoration(labelText: 'Enter relation'),
            onChanged: (v) => fields['guardian_relation'] = v,
          ),
        ],
        const SizedBox(height: 12),
        PickerField(
          label: 'Family Type',
          value: familyTypeValue,
          options: _identityOptions(_familyTypeOptions),
          onChanged: (v) => setState(() => fields['family_type'] = v == 'Other' ? _familyTypeOtherController.text.trim() : v),
        ),
        if (familyTypeValue == 'Other') ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _familyTypeOtherController,
            decoration: const InputDecoration(labelText: 'Enter family type'),
            onChanged: (v) => fields['family_type'] = v,
          ),
        ],
        const SizedBox(height: 16),
        const Text('Languages', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final lang in _languageOptions)
              FilterChip(
                label: Text(lang),
                selected: languages.contains(lang),
                selectedColor: MatchmakerTheme.plum.withValues(alpha: 0.2),
                onSelected: (on) => setState(() {
                  on ? languages.add(lang) : languages.remove(lang);
                  fields['languages'] = languages.toList();
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _languageOtherController,
          decoration: const InputDecoration(labelText: 'Other language'),
          onChanged: (v) => fields['language_other'] = v,
        ),
      ],
    );
  }
}

class _AboutPrefsStep extends StatefulWidget {
  final Map<String, dynamic> fields;
  const _AboutPrefsStep({required this.fields});

  @override
  State<_AboutPrefsStep> createState() => _AboutPrefsStepState();
}

class _AboutPrefsStepState extends State<_AboutPrefsStep> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fields = widget.fields;
    final maritalLabels = _maritalStatusOptions(l10n);

    return _StepScaffold(
      title: l10n.walkInStepAboutPrefs,
      children: [
        TextFormField(initialValue: fields['about'] as String?, decoration: const InputDecoration(labelText: 'About'), maxLines: 3, onChanged: (v) => fields['about'] = v),
        const SizedBox(height: 12),
        TextFormField(initialValue: fields['expectations'] as String?, decoration: const InputDecoration(labelText: 'Expectations'), maxLines: 3, onChanged: (v) => fields['expectations'] = v),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: fields['pref_min_age'] as String?,
                decoration: InputDecoration(labelText: '${l10n.walkInPrefMinAge} *'),
                keyboardType: TextInputType.number,
                inputFormatters: wholeNumberFormatters(maxDigits: 2),
                onChanged: (v) => fields['pref_min_age'] = v,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: fields['pref_max_age'] as String?,
                decoration: InputDecoration(labelText: '${l10n.walkInPrefMaxAge} *'),
                keyboardType: TextInputType.number,
                inputFormatters: wholeNumberFormatters(maxDigits: 2),
                onChanged: (v) => fields['pref_max_age'] = v,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _MultiPick(
          title: '${l10n.walkInPrefSect} *',
          hint: l10n.walkInPickOneOrMoreOrAny,
          anyLabel: l10n.reqAny,
          options: _identityOptions(_sectOptions),
          selected: (fields['pref_sect'] as List?)?.cast<String>() ?? const [],
          onChanged: (list) => setState(() => fields['pref_sect'] = list),
        ),
        const SizedBox(height: 16),
        _MultiPick(
          title: '${l10n.walkInPrefMarital} *',
          hint: l10n.walkInPickOneOrMoreOrAny,
          anyLabel: l10n.reqAny,
          options: maritalLabels,
          selected: (fields['pref_marital_status'] as List?)?.cast<String>() ?? const [],
          onChanged: (list) => setState(() => fields['pref_marital_status'] = list),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
          child: Text(
            l10n.walkInCnicNote,
            style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

/// One or more choices, or "Any" (which clears the others). Sent as a list;
/// "Any" alone is sent as ['Any'].
class _MultiPick extends StatelessWidget {
  final String title;
  final String hint;
  final String anyLabel;
  final Map<String, String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const _MultiPick({
    required this.title,
    required this.hint,
    required this.anyLabel,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isAny = selected.contains(_prefAny);
    final chosen = selected.where((s) => s != _prefAny).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(hint, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            FilterChip(
              label: Text(anyLabel),
              selected: isAny,
              selectedColor: MatchmakerTheme.gold.withValues(alpha: 0.35),
              onSelected: (on) => onChanged(on ? [_prefAny] : <String>[]),
            ),
            for (final entry in options.entries)
              FilterChip(
                label: Text(entry.value),
                selected: !isAny && chosen.contains(entry.key),
                selectedColor: MatchmakerTheme.plum.withValues(alpha: 0.2),
                onSelected: (on) {
                  final next = {...chosen};
                  on ? next.add(entry.key) : next.remove(entry.key);
                  onChanged(next.toList());
                },
              ),
          ],
        ),
      ],
    );
  }
}

// The wizard's last page (owner decision, 28 Nov 2026): counselors no longer
// collect the verification fee — customer service calls the client, verifies
// them and takes the payment. So registration ends here: show the client's
// login, make it plain the client is now waiting on verification (orange,
// "don't work them yet"), and offer the two useful next steps — tell the
// representative, and capture the client's match preferences meanwhile.
class _FinishStep extends ConsumerWidget {
  final int leadId;
  final Map<String, dynamic>? newCredentials;
  const _FinishStep({required this.leadId, this.newCredentials});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final client = ref.watch(clientDetailProvider(leadId)).valueOrNull;
    final creds = newCredentials;
    const pending = VerificationState.pending;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.green, size: 64),
          const SizedBox(height: 8),
          Text(l10n.walkInRegisteredTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          if (creds != null) _NewCredentialsCard(credentials: creds, l10n: l10n),
          if (creds == null)
            OutlinedButton.icon(
              icon: const Icon(Icons.password),
              label: Text(l10n.loginPasswordSet),
              onPressed: () => showSetLoginPasswordFlow(context, ref, leadId),
            ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pending.color.withValues(alpha: 0.1),
              border: Border.all(color: pending.color, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(pending.icon, color: pending.color, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(pending.label(l10n), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: pending.color)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.walkInPendingExplain, style: const TextStyle(fontSize: 15, height: 1.4)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                    icon: const Icon(Icons.chat_rounded),
                    label: Text(l10n.vsTellRepresentative, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    onPressed: () => contactRepresentative(
                      context,
                      ref,
                      clientName: client?['name'] as String?,
                      profileId: client?['nikah_profile_id'] as int?,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.checklist_rounded),
              label: Text(l10n.walkInFillPreferences, style: const TextStyle(fontSize: 16)),
              onPressed: () => context.pushReplacement('/clients/$leadId/requirements'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.walkInBackToClient, style: const TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

// Shown once, right on the wizard's final success screen — mirrors the
// web's one-time "New Client Credentials" card (admin/leads/show.blade.php,
// matchmaker/clients/show.blade.php). The password only ever exists in
// this response; nothing re-fetches or persists it client-side.
class _NewCredentialsCard extends StatelessWidget {
  final Map<String, dynamic> credentials;
  final AppLocalizations l10n;
  const _NewCredentialsCard({required this.credentials, required this.l10n});

  String get _message {
    final identifier = credentials['identifier'] as String? ?? '';
    final password = credentials['password'] as String? ?? '';
    final appUrl = credentials['app_url'] as String? ?? '';
    return "Assalamu Alaikum! Here's your Sallaamti login:\n"
        'Username: $identifier\n'
        'Password: $password\n'
        'Download the app: $appUrl\n'
        "Log in and you'll be asked to set your own password.";
  }

  @override
  Widget build(BuildContext context) {
    final identifier = credentials['identifier'] as String? ?? '';
    final password = credentials['password'] as String? ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: MatchmakerTheme.gold, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(l10n.newCredentialsTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14), textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(l10n.newCredentialsExplain, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(label: Text(identifier)),
              Chip(label: Text(password, style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.copy),
            label: Text(l10n.newCredentialsCopy),
            style: ElevatedButton.styleFrom(backgroundColor: MatchmakerTheme.gold, foregroundColor: Colors.black87),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _message));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.newCredentialsCopied)));
              }
            },
          ),
        ],
      ),
    );
  }
}
