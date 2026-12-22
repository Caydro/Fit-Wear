import 'dart:math' as math;

import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Window widths where the layout changes (Material 3 window size classes).
abstract final class Breakpoints {
  /// Large phones in landscape, foldables, small tablets: side navigation.
  static const double medium = 600;

  /// Tablets: two panes next to each other.
  static const double expanded = 840;

  /// Below this height (a phone on its side) secondary chrome gives way to content.
  static const double shortHeight = 480;

  /// Lines, forms and buttons stop growing here; the rest becomes margin.
  static const double contentWidth = 640;

  /// Single-column pages with one main button (sign-in, onboarding).
  static const double narrowContentWidth = 440;
}

/// Layout questions, answered for the pane the widget is in (see [PaneScope]).
extension AdaptiveContext on BuildContext {
  double get _width => MediaQuery.sizeOf(this).width;

  bool get isMediumUp => _width >= Breakpoints.medium;

  bool get isExpanded => _width >= Breakpoints.expanded;

  bool get isShort => MediaQuery.sizeOf(this).height < Breakpoints.shortHeight;

  /// Room for two panes: a tablet, or a phone on its side.
  bool get fitsTwoPanes {
    final size = MediaQuery.sizeOf(this);
    return size.width >= Breakpoints.expanded ||
        (size.width >= Breakpoints.medium && size.width > size.height);
  }

  /// Side margin that keeps content at a readable width and clear of display cut-outs.
  double pageGutter([double min = AppSpacing.md, double maxWidth = Breakpoints.contentWidth]) {
    final cutouts = MediaQuery.paddingOf(this);
    return math.max(min + math.max(cutouts.left, cutouts.right), (_width - maxWidth) / 2);
  }

  /// Padding for a page's scroll view. As padding rather than a narrow box, so the margins
  /// scroll too. Leaves room for the system bar at the bottom.
  EdgeInsets pagePadding([double all = AppSpacing.md]) => EdgeInsets.fromLTRB(
    pageGutter(all),
    all,
    pageGutter(all),
    all + MediaQuery.paddingOf(this).bottom,
  );

  /// The same for full-width rows, which bring their own small margins.
  EdgeInsets get listPadding => EdgeInsets.fromLTRB(
    pageGutter(0),
    AppSpacing.xs,
    pageGutter(0),
    AppSpacing.xs + MediaQuery.paddingOf(this).bottom,
  );
}

/// Tells everything inside how wide its pane is, so [AdaptiveContext] answers for the pane
/// instead of the whole window.
class PaneScope extends StatelessWidget {
  const PaneScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(size: Size(constraints.maxWidth, media.size.height)),
        child: child,
      );
    },
  );
}

/// Keeps a fixed bar or a small block at a readable width in the middle of a wide pane.
class CenteredContent extends StatelessWidget {
  const CenteredContent({required this.child, super.key, this.maxWidth = Breakpoints.contentWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// The action area at the bottom of a page: clear of the system bar and, with [avoidKeyboard],
/// of the keyboard.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({required this.child, super.key, this.avoidKeyboard = false});

  final Widget child;
  final bool avoidKeyboard;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md + (avoidKeyboard ? MediaQuery.viewInsetsOf(context).bottom : 0),
      ),
      child: CenteredContent(child: child),
    ),
  );
}
