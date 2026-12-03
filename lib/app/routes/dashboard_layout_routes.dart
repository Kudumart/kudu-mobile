part of 'routes.dart';

/// Bottom-nav shell.
///
/// Each tab is its own branch with its own navigator, so switching tabs keeps
/// scroll position and loaded data instead of rebuilding the page. Anything
/// opened FROM a tab is pushed on the root navigator (see [KuduNav] and the
/// typed routes below), which covers the dock — one consistent rule:
/// tabs show the dock, every other screen does not.
@TypedStatefulShellRoute<DashboardShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<HomeBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HomeScreenRoute>(path: '/home'),
      ],
    ),
    TypedStatefulShellBranch<MessagesBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<MessagesScreenRoute>(path: '/messages'),
      ],
    ),
    TypedStatefulShellBranch<CommerceBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<MyCartScreenRoute>(path: '/my-cart'),
        TypedGoRoute<MyStoreScreenRoute>(path: '/my-store'),
      ],
    ),
    TypedStatefulShellBranch<ProfileBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProfileScreenRoute>(path: '/profile'),
      ],
    ),
  ],
)
class DashboardShellRouteData extends StatefulShellRouteData {
  const DashboardShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return DashboardLayout(navigationShell: navigationShell);
  }

  static const String $restorationScopeId = 'dashboardShell';

  static Widget $navigatorContainerBuilder(
    BuildContext context,
    StatefulNavigationShell navigationShell,
    List<Widget> children,
  ) {
    return KuduTabSwitcher(
      currentIndex: navigationShell.currentIndex,
      children: children,
    );
  }
}

class HomeBranchData extends StatefulShellBranchData {
  const HomeBranchData();
}

class MessagesBranchData extends StatefulShellBranchData {
  const MessagesBranchData();
}

class CommerceBranchData extends StatefulShellBranchData {
  const CommerceBranchData();
}

class ProfileBranchData extends StatefulShellBranchData {
  const ProfileBranchData();
}

class HomeScreenRoute extends GoRouteData {
  const HomeScreenRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    // `extra: {'refresh': true}` (sent after sign-in) forces a fresh Home.
    final shouldRefresh =
        (state.extra as Map<String, dynamic>?)?['refresh'] ?? false;
    return NoTransitionPage<void>(
      key: state.pageKey,
      child: HomeScreen(key: shouldRefresh ? UniqueKey() : null),
    );
  }
}

class MessagesScreenRoute extends GoRouteData {
  const MessagesScreenRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage<void>(
        key: state.pageKey,
        child: const MessagesScreen(),
      );
}

class MyStoreScreenRoute extends GoRouteData {
  const MyStoreScreenRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage<void>(
        key: state.pageKey,
        child: const MyStoreScreen(),
      );
}

class MyCartScreenRoute extends GoRouteData {
  const MyCartScreenRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage<void>(
        key: state.pageKey,
        child: const MyCartScreen(),
      );
}

class ProfileScreenRoute extends GoRouteData {
  const ProfileScreenRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage<void>(
        key: state.pageKey,
        child: const ProfileScreen(),
      );
}

/// Keeps every tab alive (IndexedStack semantics) while cross-fading with a
/// small lift between them — the only tab-switch motion in the app.
class KuduTabSwitcher extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;

  const KuduTabSwitcher({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  @override
  State<KuduTabSwitcher> createState() => _KuduTabSwitcherState();
}

class _KuduTabSwitcherState extends State<KuduTabSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant KuduTabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: i != widget.currentIndex,
            child: TickerMode(
              enabled: i == widget.currentIndex,
              // Same wrapper for every tab so the branch navigators keep
              // their element (and state) when the active tab changes.
              child: FadeTransition(
                opacity: i == widget.currentIndex
                    ? curved
                    : const AlwaysStoppedAnimation<double>(1),
                child: SlideTransition(
                  position: i == widget.currentIndex
                      ? Tween<Offset>(
                          begin: const Offset(0, 0.015),
                          end: Offset.zero,
                        ).animate(curved)
                      : const AlwaysStoppedAnimation<Offset>(Offset.zero),
                  child: widget.children[i],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
