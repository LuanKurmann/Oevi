import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oevi/app/home_shell.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/features/departures/presentation/departure_board_screen.dart';
import 'package:oevi/features/disruptions/presentation/disruptions_screen.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/more/presentation/about_screen.dart';
import 'package:oevi/features/more/presentation/more_screen.dart';
import 'package:oevi/features/more/presentation/privacy_screen.dart';
import 'package:oevi/features/nearby/presentation/nearby_screen.dart';
import 'package:oevi/features/onboarding/application/onboarding_controller.dart';
import 'package:oevi/features/onboarding/presentation/onboarding_screen.dart';
import 'package:oevi/features/routines/presentation/routines_screen.dart';
import 'package:oevi/features/search/presentation/search_screen.dart';
import 'package:oevi/features/settings/presentation/appearance_screen.dart';
import 'package:oevi/features/stops/application/stop_providers.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/today/presentation/today_screen.dart';

/// Router mit vier Tabs; jeder Tab behält seinen eigenen Navigationsstapel.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.today,
    // Erster Start: zuerst das Onboarding.
    redirect: (context, state) =>
        !ref.read(onboardingDoneProvider) &&
            state.matchedLocation != Routes.welcome
        ? Routes.welcome
        : null,
    routes: [
      GoRoute(
        path: Routes.welcome,
        builder: (_, _) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (_, _) => const TodayScreen(),
                routes: [_stopRoute()],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.search,
                builder: (_, _) => const SearchScreen(),
                routes: [
                  _stopRoute(),
                  GoRoute(
                    path: 'naehe',
                    builder: (_, _) => const NearbyScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.disruptions,
                builder: (_, _) => const DisruptionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.more,
                builder: (_, _) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'routinen',
                    builder: (_, _) => const RoutinesScreen(),
                  ),
                  GoRoute(
                    path: 'darstellung',
                    builder: (_, _) => const AppearanceScreen(),
                  ),
                  GoRoute(
                    path: 'datenschutz',
                    builder: (_, _) => const PrivacyScreen(),
                  ),
                  GoRoute(
                    path: 'ueber',
                    builder: (_, _) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Abfahrtstafel: Die Haltestelle kommt als `extra` mit (inkl.
/// Verkehrsmitteln), sonst aus Pfad und Query (z. B. nach Neustart) oder –
/// beim Deep Link aus dem Homescreen-Widget – aus Favoriten bzw. Verlauf.
GoRoute _stopRoute() => GoRoute(
  path: Routes.stopSegment,
  builder: (context, state) {
    final extra = state.extra;
    if (extra is Stop) return DepartureBoardScreen(stop: extra);
    final id = state.pathParameters['id']!;
    final container = ProviderScope.containerOf(context, listen: false);
    final known = [
      for (final f in container.read(favoritesProvider)) f.stop,
      ...container.read(recentStopsProvider),
    ].where((s) => s.id == id).firstOrNull;
    final name = state.uri.queryParameters['name'];
    return DepartureBoardScreen(
      stop: known ?? Stop(id: id, name: name ?? id),
    );
  },
);
