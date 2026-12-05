import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/gentle_float.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/onboarding/application/onboarding_controller.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Drei kurze Schritte beim ersten Start (Konzept §3.2): Övi stellt sich
/// vor, erste Haltestelle, Routinen und Benachrichtigungen. Jederzeit
/// überspringbar; die Erlaubnis für Benachrichtigungen kommt erst mit der
/// ersten Routine.
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  static const pageCount = 3;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish([String route = Routes.today]) async {
    unawaited(HapticFeedback.mediumImpact());
    await ref.read(onboardingDoneProvider.notifier).finish();
    if (mounted) context.go(route);
  }

  void _next() {
    if (_page == OnboardingScreen.pageCount - 1) {
      unawaited(_finish());
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _pages.jumpToPage(_page + 1);
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final accent = ref.watch(
      settingsControllerProvider.select((s) => s.accent),
    );
    final last = _page == OnboardingScreen.pageCount - 1;

    final pages = [
      _Page(
        illustration: GentleFloat(
          child: OeviIllustration(
            OeviAssets.mascotForAccent(accent),
            width: 180,
            height: 180,
          ),
        ),
        title: l10n.onboardingWelcomeTitle,
        message: l10n.onboardingWelcomeMessage,
      ),
      _Page(
        illustration: const OeviIllustration(
          OeviAssets.noFavorites,
          width: 220,
          height: 180,
        ),
        title: l10n.onboardingStopTitle,
        message: l10n.onboardingStopMessage,
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => unawaited(_finish(Routes.search)),
            icon: const Icon(Icons.search_rounded),
            label: Text(l10n.onboardingSearch),
          ),
          OutlinedButton.icon(
            onPressed: () => unawaited(_finish(Routes.nearby)),
            icon: const Icon(Icons.near_me_rounded),
            label: Text(l10n.onboardingNearby),
          ),
        ],
      ),
      _Page(
        illustration: SizedBox(
          width: 200,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              OeviIllustration(
                OeviAssets.mascotForAccent(accent),
                width: 150,
                height: 150,
              ),
              Positioned(right: 6, top: 4, child: _Bell(color: scheme.primary)),
            ],
          ),
        ),
        title: l10n.onboardingRoutineTitle,
        message: l10n.onboardingRoutineMessage,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.all(OeviSpacing.sm),
                child: TextButton(
                  onPressed: () => unawaited(_finish()),
                  child: Text(l10n.onboardingSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: pages,
              ),
            ),
            Semantics(
              label: l10n.onboardingStep(_page + 1, OnboardingScreen.pageCount),
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < OnboardingScreen.pageCount; i++)
                    AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? scheme.primary
                            : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(OeviRadius.pill),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(OeviSpacing.xl),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(last ? l10n.onboardingDone : l10n.onboardingNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const new({
    required this.illustration,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  final Widget illustration;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: OeviSpacing.xl),
        child: Column(
          children: [
            ExcludeSemantics(child: illustration),
            const SizedBox(height: OeviSpacing.xl),
            Semantics(
              header: true,
              child: Text(
                title,
                style: text.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: OeviSpacing.md),
            Text(
              message,
              style: text.bodyLarge?.copyWith(color: text.bodySmall?.color),
              textAlign: TextAlign.center,
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: OeviSpacing.xl),
              Wrap(
                spacing: OeviSpacing.sm,
                runSpacing: OeviSpacing.sm,
                alignment: WrapAlignment.center,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Glocke, die sanft schwingt (Konzept §4.3); still bei reduzierter
/// Bewegung.
class _Bell extends StatefulWidget {
  const new({required this.color});

  final Color color;

  @override
  State<_Bell> createState() => _BellState();
}

class _BellState extends State<_Bell> with SingleTickerProviderStateMixin {
  late final AnimationController _swing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _swing.stop();
    } else if (!_swing.isAnimating) {
      _swing.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _swing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _swing,
    builder: (context, child) => Transform.rotate(
      angle: (Curves.easeInOut.transform(_swing.value) - 0.5) * 0.5,
      alignment: Alignment.topCenter,
      child: child,
    ),
    child: Container(
      padding: const EdgeInsets.all(OeviSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.notifications_active_rounded,
        size: 36,
        color: widget.color,
      ),
    ),
  );
}
