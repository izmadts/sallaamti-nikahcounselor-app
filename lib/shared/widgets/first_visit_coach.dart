import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/storage/secure_store.dart';
import '../../l10n/generated/app_localizations.dart';

// The hand-pointer guide (owner-approved plan, phase 1, 28 Nov 2026): the
// first time a counselor opens a screen, the screen dims, one control stays
// lit, an animated hand taps it, and a bubble says in plain words what it
// does. Tap anywhere to go to the next tip. Shown once per screen per phone
// (SecureStore tour flags); "Show the guide again" in Help & more resets it.
class CoachStep {
  final GlobalKey target;
  final String text;
  const CoachStep(this.target, this.text);
}

class FirstVisitCoach {
  static bool _showing = false;

  // Never pop a tour over widget tests (they'd also trip on its timer).
  static final bool _underTest = Platform.environment.containsKey('FLUTTER_TEST');

  // Call after the screen's first frame. Steps whose target isn't on
  // screen (e.g. no tasks yet) are skipped.
  static Future<void> maybeShow(BuildContext context, String tourKey, List<CoachStep> steps) async {
    if (_showing || _underTest) return;
    if (await SecureStore.hasSeenTour(tourKey)) return;
    if (!context.mounted) return;
    final visible = steps.where((s) => s.target.currentContext != null).toList();
    if (visible.isEmpty) return;

    _showing = true;
    await SecureStore.markTourSeen(tourKey);
    if (!context.mounted) {
      _showing = false;
      return;
    }
    await Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: false,
      pageBuilder: (_, _, _) => _CoachOverlay(steps: visible),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    ));
    _showing = false;
  }
}

// Owns one GlobalKey per tip (kept in State, so a screen pushed twice never
// shares keys), hands them to the builder to attach to controls, and starts
// the tour shortly after the screen has settled. Wrap the loaded content —
// not the loading spinner — so the targets actually exist.
class CoachTrigger extends StatefulWidget {
  final String tourKey;
  final List<String> Function(AppLocalizations l10n) texts;
  final Widget Function(BuildContext context, List<GlobalKey> keys) builder;
  const CoachTrigger({super.key, required this.tourKey, required this.texts, required this.builder});

  @override
  State<CoachTrigger> createState() => _CoachTriggerState();
}

class _CoachTriggerState extends State<CoachTrigger> {
  late List<GlobalKey> _keys;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(8, (_) => GlobalKey());
    if (FirstVisitCoach._underTest) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      final texts = widget.texts(AppLocalizations.of(context)!);
      await FirstVisitCoach.maybeShow(context, widget.tourKey, [
        for (var i = 0; i < texts.length; i++) CoachStep(_keys[i], texts[i]),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _keys);
}

class _CoachOverlay extends StatefulWidget {
  final List<CoachStep> steps;
  const _CoachOverlay({required this.steps});

  @override
  State<_CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<_CoachOverlay> with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _tap = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  Rect? _targetRect() {
    final box = widget.steps[_index].target.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _next() {
    if (_index < widget.steps.length - 1) {
      setState(() => _index++);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final rect = _targetRect()?.inflate(8) ?? Rect.fromCenter(center: size.center(Offset.zero), width: 0, height: 0);
    final isLast = _index == widget.steps.length - 1;
    // Bubble goes below the target if it's in the top half, else above.
    final bubbleBelow = rect.center.dy < size.height / 2;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _next,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _ScrimPainter(rect))),
            // Animated hand pressing the lit control.
            AnimatedBuilder(
              animation: _tap,
              builder: (context, _) {
                final t = reduceMotion ? 0.0 : Curves.easeInOut.transform(_tap.value);
                return Positioned(
                  left: rect.center.dx - 8 + 14 * (1 - t),
                  top: rect.center.dy - 4 + 18 * (1 - t),
                  child: Transform.scale(
                    scale: 1 - 0.12 * t,
                    child: const Icon(Icons.touch_app_rounded, size: 64, color: Colors.white, shadows: [Shadow(blurRadius: 8, color: Colors.black54)]),
                  ),
                );
              },
            ),
            Positioned(
              left: 20,
              right: 20,
              top: bubbleBelow ? (rect.bottom + 70).clamp(0, size.height - 200) : null,
              bottom: bubbleBelow ? null : (size.height - rect.top + 24).clamp(0, size.height - 200),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(widget.steps[_index].text, style: const TextStyle(fontSize: 18, height: 1.4, fontWeight: FontWeight.w700, color: Colors.black87)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text('${_index + 1} / ${widget.steps.length}', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                        const Spacer(),
                        ElevatedButton(
                          // Theme buttons are full width; next to a Spacer that breaks the row.
                          style: ElevatedButton.styleFrom(minimumSize: const Size(96, 46)),
                          onPressed: _next,
                          child: Text(isLast ? l10n.coachDone : l10n.coachNext, style: const TextStyle(fontSize: 16)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dark scrim with a rounded hole over the target.
class _ScrimPainter extends CustomPainter {
  final Rect hole;
  _ScrimPainter(this.hole);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(16)));
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: 0.72));
    canvas.drawRRect(
      RRect.fromRectAndRadius(hole, const Radius.circular(16)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.hole != hole;
}
