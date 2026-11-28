import 'package:flutter/material.dart';

import '../../core/theme/matchmaker_theme.dart';
import '../../features/guide/domain/step_help_content.dart';
import '../../l10n/generated/app_localizations.dart';

// Opens the per-step tooltip: "What to do here" and "Be careful" (owner
// decision, 28 Nov 2026). Big text, icons, plain words.
Future<void> showStepHelp(BuildContext context, HelpStep step) {
  final l10n = AppLocalizations.of(context)!;
  final help = StepHelpContent.of(step, Localizations.localeOf(context).languageCode);

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(help.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _HelpSection(
              icon: Icons.check_circle_rounded,
              color: Colors.green.shade700,
              heading: l10n.helpWhatToDo,
              lines: help.todo,
            ),
            const SizedBox(height: 16),
            _HelpSection(
              icon: Icons.warning_amber_rounded,
              color: Colors.orange.shade800,
              heading: l10n.helpBeCareful,
              lines: help.careful,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.helpGotIt, style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HelpSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String heading;
  final List<String> lines;
  const _HelpSection({required this.icon, required this.color, required this.heading, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(heading, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Icon(Icons.circle, size: 7, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(line, style: const TextStyle(fontSize: 15.5, height: 1.45))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Round "?" button for app bars.
class StepHelpButton extends StatelessWidget {
  final HelpStep step;
  const StepHelpButton({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context)!.helpWhatToDo,
      icon: const Icon(Icons.help_rounded),
      onPressed: () => showStepHelp(context, step),
    );
  }
}

// Full-width strip at the top of a step: "ⓘ What do I do here?" — easier
// to find than an app-bar icon for someone new to smartphones.
class StepHelpStrip extends StatelessWidget {
  final HelpStep step;
  const StepHelpStrip({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: MatchmakerTheme.plum.withValues(alpha: 0.08),
      child: InkWell(
        onTap: () => showStepHelp(context, step),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.info_rounded, color: MatchmakerTheme.plum),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.helpStripLabel,
                  style: const TextStyle(color: MatchmakerTheme.plum, fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: MatchmakerTheme.plum),
            ],
          ),
        ),
      ),
    );
  }
}
