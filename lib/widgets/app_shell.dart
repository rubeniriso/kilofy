import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_app/autopilot/autopilot_header.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';
import 'package:gym_app/widgets/update_notice.dart';

/// The bottom bar on Home, for the first tips to point at.
final homeNavigationKey = GlobalKey();

/// The tabs of the bottom bar: route, name and icons.
const _tabs = [
  ('/', 'Today', Icons.home_outlined, Icons.home),
  ('/plan', 'Plan', Icons.calendar_month_outlined, Icons.calendar_month),
  ('/progress', 'Progress', Icons.show_chart, Icons.show_chart),
  ('/more', 'More', Icons.more_horiz, Icons.more_horiz),
];

final _routinePage = RegExp(r'^/routines/\d+$');

/// The catalog, an exercise and a workout being edited.
final _exercisePage = RegExp(
  r'^/(exercises(/[^/]+/history)?|routines/\d+/(progress|workouts)/[^/]+)$',
);

/// Frame of every screen: its app bar, the bar of a running workout and, on
/// the four tabs, the bottom bar. The screens opened from a tab have a back
/// button instead.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final location = GoRouterState.of(context).matchedLocation;
    final onHome = location == '/';
    final tab = _tabs.indexWhere((tab) => tab.$1 == location);

    // These draw their own top row, with their actions.
    final ownBar =
        tab > 0 ||
        location.endsWith('/autopilot') ||
        location.endsWith('/log') ||
        _routinePage.hasMatch(location) ||
        _exercisePage.hasMatch(location);

    return Scaffold(
      appBar: ownBar
          ? null
          : AppBar(
              title: onHome ? const _Brand() : Text(_title(s, location)),
              titleSpacing: onHome ? 20 : 4,
              automaticallyImplyLeading: false,
              leading: onHome ? null : const BackButton(),
              actions: [if (onHome) const _CalendarButton()],
            ),
      bottomNavigationBar: tab < 0
          ? null
          : NavigationBar(
              key: onHome ? homeNavigationKey : null,
              selectedIndex: tab,
              onDestinationSelected: (index) {
                if (index != tab) {
                  context.go(_tabs[index].$1);
                }
              },
              destinations: [
                for (final (path, label, icon, selected) in _tabs)
                  NavigationDestination(
                    key: Key('nav-${path.substring(1)}'),
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: s.text(label),
                  ),
              ],
            ),
      // Every screen ends above the phone's navigation bar (Android buttons
      // or gestures), so no list or button stays under it. Screens don't
      // need their own bottom SafeArea.
      body: SafeArea(
        top: ownBar,
        child: Column(
          children: [
            AutopilotHeader(location: location),
            if (onHome) const UpdateNotice(),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// Opens the calendar of what was trained, once there is a routine.
class _CalendarButton extends ConsumerWidget {
  const _CalendarButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(homeProvider).value?.routineId == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        key: const Key('home-calendar'),
        tooltip: context.s.text('Open calendar'),
        onPressed: () => context.go('/progress?view=calendar'),
        icon: const Icon(Icons.calendar_month_outlined),
      ),
    );
  }
}

/// Logo and name, as the title of Home.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(size: 30),
        const SizedBox(width: 10),
        Text('Kilofy', semanticsLabel: 'Kilofy, ${context.s.text('Home')}'),
      ],
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: Image.asset(
        'assets/branding/logo.png',
        width: size,
        height: size,
        cacheWidth: 160,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

String _title(AppStrings s, String location) {
  if (location == '/log' || location.endsWith('/log')) {
    return s.text('Log session');
  }
  if (location == '/autopilot' || location.endsWith('/autopilot')) {
    return s.text('Train');
  }
  if (location.contains('/days/')) {
    return s.text('Day');
  }
  if (location.contains('/workouts/')) {
    return s.text('Workout');
  }
  if (location.contains('/progress')) {
    return s.text('Progress');
  }
  if (location.endsWith('/history')) {
    return s.text('History');
  }
  if (location == '/summary') {
    return s.text('Summary');
  }
  if (location == '/backup') {
    return s.text('Backup');
  }
  if (location == '/bodyweight') {
    return s.text('Body weight');
  }
  if (location == '/equipment') {
    return s.text('My equipment');
  }
  if (location == '/weights') {
    return s.text('Weights and progression');
  }
  if (location == '/records') {
    return s.text('Records');
  }
  if (location == '/health') {
    return s.text('Widget and Health Connect');
  }
  if (location == '/routines/new') {
    return s.text('New routine');
  }
  if (location.startsWith('/routines')) {
    return s.text('Routines');
  }
  return 'Kilofy';
}
