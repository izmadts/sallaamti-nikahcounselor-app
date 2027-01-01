import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/state/locale_controller.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/support/representative_contact.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/brand_top_bar.dart';
import '../../auth/state/auth_controller.dart';
import 'delete_account_screen.dart';

void _showLockedMessage(BuildContext context, AppLocalizations l10n) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.featureLockedMessage)));
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider).user;
    final currentLocale = ref.watch(localeControllerProvider)?.languageCode ?? 'en';

    return Scaffold(
      appBar: const BrandTopBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null) _ProfilePhotoCard(name: user.name, avatarUrl: user.avatarUrl),
          // Help first (owner-approved plan): customer service on WhatsApp,
          // then the guide.
          Card(
            color: Colors.green.shade50,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(backgroundColor: Colors.green.shade700, child: const Icon(Icons.support_agent_rounded, color: Colors.white)),
              title: Text(l10n.moreContactRepresentative, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              subtitle: Text(l10n.moreContactRepresentativeSub),
              onTap: () => contactRepresentative(context, ref),
            ),
          ),
          // Customer service (CR, 29 Dec 2026): the Verify queue.
          if (user?.isCsr ?? false)
            Card(
              color: Colors.indigo.shade600,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.fact_check_rounded, color: Colors.indigo)),
                title: Text(l10n.verifyQueueTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white)),
                subtitle: Text(l10n.verifyQueueSub, style: const TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white),
                onTap: () => context.push('/verify-queue'),
              ),
            ),
          _MoreTile(icon: Icons.menu_book_outlined, label: l10n.guideTitle, onTap: () => context.push('/guide')),
          _MoreTile(
            icon: Icons.touch_app_rounded,
            label: l10n.moreReplayTours,
            onTap: () async {
              await SecureStore.resetTours();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.moreReplayToursDone)));
              }
            },
          ),
          const Divider(height: 24),
          _MoreTile(
            icon: Icons.language,
            label: currentLocale == 'en' ? l10n.urdu : l10n.english,
            onTap: () => ref.read(localeControllerProvider.notifier).choose(currentLocale == 'en' ? 'ur' : 'en'),
          ),
          _MoreTile(icon: Icons.card_giftcard_outlined, label: l10n.packagesTitle, onTap: () => context.push('/packages')),
          _MoreTile(icon: Icons.payments_outlined, label: l10n.commissionTitle, onTap: () => context.push('/commission')),
          _MoreTile(icon: Icons.trending_up, label: l10n.performanceTitle, onTap: () => context.push('/performance')),
          // Referral link is certified-only (trainee-access addendum) — kept
          // visible but greyed/intercepted below Certified, same spirit as
          // the Browse bottom-nav destination.
          _MoreTile(
            icon: Icons.qr_code,
            label: (user?.hasFeature('referral') ?? true) ? l10n.referralTitle : '🔒 ${l10n.referralTitle}',
            locked: !(user?.hasFeature('referral') ?? true),
            onTap: (user?.hasFeature('referral') ?? true) ? () => context.push('/referral') : () => _showLockedMessage(context, l10n),
          ),
          _MoreTile(icon: Icons.verified_outlined, label: l10n.applicationTitle, onTap: () => context.push('/application')),
          // Owner, 1 Jan 2027: the old training guide & quiz only while the
          // counselor is still in Training; everyone else has the Nikah
          // Counselor Guide above.
          if (user?.ncStage == 'training')
            _MoreTile(icon: Icons.school_outlined, label: l10n.moreTrainingGuide, onTap: () => context.push('/training-guide')),
          _MoreTile(icon: Icons.account_balance_outlined, label: l10n.paymentAccountsTitle, onTap: () => context.push('/payment-accounts')),
          const Divider(height: 32),
          // Google Play account-deletion policy (1 Jan 2027).
          _MoreTile(
            icon: Icons.delete_forever_outlined,
            label: l10n.deleteAccountTitle,
            color: Colors.red.shade700,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DeleteAccountScreen())),
          ),
          _MoreTile(
            icon: Icons.logout,
            label: l10n.logout,
            color: Colors.redAccent,
            onTap: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}

// Owner, 27 Dec 2026: the counselor sets their own picture (DP) here.
// Without one the server sends the Sallaamti "Nikah Counselor" badge; the
// application selfie is never used (internal identity check only).
class _ProfilePhotoCard extends ConsumerStatefulWidget {
  final String name;
  final String avatarUrl;
  const _ProfilePhotoCard({required this.name, required this.avatarUrl});

  @override
  ConsumerState<_ProfilePhotoCard> createState() => _ProfilePhotoCardState();
}

class _ProfilePhotoCardState extends ConsumerState<_ProfilePhotoCard> {
  bool _uploading = false;

  // An uploaded picture is served by /api/v1/avatar/{id}; anything else is
  // the default badge.
  bool get _hasOwnPhoto => widget.avatarUrl.contains('/avatar/');

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.morePhotoCamera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.morePhotoGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 1024, maxHeight: 1024);
    if (picked == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      final res = await ref.read(apiClientProvider).postMultipart('/profile/avatar', files: {'avatar': File(picked.path)});
      await ref.read(authControllerProvider.notifier).refreshUser();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message']?.toString() ?? l10n.moreChangePhoto)));
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.morePhotoFailed)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Stack(
              children: [
                AuthAvatar(key: ValueKey(widget.avatarUrl), url: widget.avatarUrl, name: widget.name, radius: 34),
                if (_uploading)
                  const Positioned.fill(
                    child: CircleAvatar(backgroundColor: Colors.black38, child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(l10n.morePhotoHint, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: MatchmakerTheme.plum, visualDensity: VisualDensity.compact),
                    onPressed: _uploading ? null : _pick,
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: Text(_hasOwnPhoto ? l10n.moreChangePhoto : l10n.moreSetPhoto),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool locked;
  const _MoreTile({required this.icon, required this.label, required this.onTap, this.color, this.locked = false});

  @override
  Widget build(BuildContext context) {
    final lockedColor = locked ? Colors.grey.shade400 : null;
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color ?? lockedColor ?? MatchmakerTheme.plum),
        title: Text(label, style: TextStyle(color: color ?? lockedColor)),
        trailing: color == null ? const Icon(Icons.chevron_right) : null,
        onTap: onTap,
      ),
    );
  }
}
