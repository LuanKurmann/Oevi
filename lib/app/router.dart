import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oevi/app/home_shell.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/features/disruptions/presentation/disruptions_screen.dart';
import 'package:oevi/features/more/presentation/about_screen.dart';
import 'package:oevi/features/more/presentation/more_screen.dart';
import 'package:oevi/features/more/presentation/privacy_screen.dart';
import 'package:oevi/features/search/presentation/search_screen.dart';
import 'package:oevi/features/settings/presentation/appearance_screen.dart';
import 'package:oevi/features/today/presentation/today_screen.dart';

/// Router mit vier Tabs; jeder Tab behält seinen eigenen Navigationsstapel.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.today,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (_, _) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.search,
                builder: (_, _) => const SearchScreen(),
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
