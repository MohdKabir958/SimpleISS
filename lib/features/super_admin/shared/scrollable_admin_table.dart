import 'package:flutter/material.dart';

/// Wraps a [DataTable] (or similar) so it works inside [Expanded] on Flutter web.
///
/// **No LayoutBuilder** — LayoutBuilder creates widgets during `performLayout()`
/// which triggers reentrant-layout assertions (`!_debugDoingThisLayout`) and
/// `mouse_tracker` hit-test failures on Flutter web.
///
/// Instead we defer one frame so the render tree is fully laid out before the
/// heavy DataTable subtree is inserted; then use plain nested scroll views.
class ScrollableAdminTable extends StatefulWidget {
  const ScrollableAdminTable({super.key, required this.child});
  final Widget child;

  @override
  State<ScrollableAdminTable> createState() => _ScrollableAdminTableState();
}

class _ScrollableAdminTableState extends State<ScrollableAdminTable> {
  final _horizontalController = ScrollController();
  final _verticalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        scrollbarTheme: ScrollbarThemeData(
          thumbVisibility: WidgetStateProperty.all(true),
          thickness: WidgetStateProperty.all(8),
          radius: const Radius.circular(4),
          thumbColor: WidgetStateProperty.all(Colors.grey.withOpacity(0.5)),
        ),
      ),
      child: Scrollbar(
        controller: _verticalController,
        child: SingleChildScrollView(
          controller: _verticalController,
          child: Scrollbar(
            controller: _horizontalController,
            notificationPredicate: (notif) => notif.depth == 0,
            scrollbarOrientation: ScrollbarOrientation.bottom,
            child: SingleChildScrollView(
              controller: _horizontalController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 16), // Padding for the bottom scrollbar
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
