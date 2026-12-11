import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shows a modal bottom sheet whose content stays above the phone's
/// system navigation bar (Android buttons or gesture bar).
///
/// Flutter's [showModalBottomSheet] lets the sheet reach the bottom edge of
/// the screen, so on edge-to-edge Android the last buttons (Save, Delete...)
/// end up under the navigation bar. Every sheet in the app goes through here
/// so they all get the bottom inset. When the keyboard is open it already
/// covers the navigation bar (sheets pad themselves by the keyboard height),
/// so only the part of the bar the keyboard doesn't cover is added.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool showDragHandle = true,
  bool useSafeArea = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    showDragHandle: showDragHandle,
    useSafeArea: useSafeArea,
    builder: (context) => _AboveNavigationBar(child: builder(context)),
  );
}

class _AboveNavigationBar extends StatelessWidget {
  const _AboveNavigationBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navigationBar = MediaQuery.viewPaddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: math.max(0, navigationBar - keyboard)),
      // The inset is applied here, so a SafeArea inside the sheet must not
      // add it again.
      child: MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: child,
      ),
    );
  }
}
