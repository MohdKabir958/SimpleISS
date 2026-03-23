import 'package:flutter/material.dart';

/// Wraps a [DataTable] (or similar) so it works inside [Expanded] on Flutter web.
///
/// **No LayoutBuilder** — LayoutBuilder creates widgets during `performLayout()`
/// which triggers reentrant-layout assertions (`!_debugDoingThisLayout`) and
/// `mouse_tracker` hit-test failures on Flutter web.
///
/// Instead we defer one frame so the render tree is fully laid out before the
/// heavy DataTable subtree is inserted; then use plain nested scroll views.
class ScrollableAdminTable extends StatelessWidget {
  const ScrollableAdminTable({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: child,
      ),
    );
  }
}
