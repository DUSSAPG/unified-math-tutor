import 'package:flutter/widgets.dart';

/// A scrolling body with a call-to-action footer (Continue / Validate /
/// Next / Finish) that is pinned below the body when there is room for it,
/// and otherwise scrolls with the body (MI-PRODUCT-01).
///
/// A pinned footer is always on screen, which is what a tall portrait phone
/// or tablet wants. But on a short viewport (phone landscape, keyboard open)
/// or at a large text size, the pinned footer alone can be taller than the
/// space it is given: the body shrinks to nothing and the footer overflows
/// (RenderFlex overflow at Pixel 6a landscape, 2x text). In that case the
/// footer moves to the end of the scrolling content, so every control is
/// still reachable by scrolling and nothing is clipped.
///
/// The footer is pinned when the available height is at least
/// [minPinnedHeight] multiplied by the effective text scale (at least 1).
class AdaptiveFooterLayout extends StatelessWidget {
  const AdaptiveFooterLayout({
    super.key,
    required this.body,
    required this.footer,
    this.header,
    this.bodyPadding = EdgeInsets.zero,
    this.minPinnedHeight = 440,
    this.scrollKey,
  });

  /// Fixed above the body when pinned; scrolls with it otherwise.
  final Widget? header;
  final Widget body;
  final Widget footer;
  final EdgeInsetsGeometry bodyPadding;
  final double minPinnedHeight;
  final Key? scrollKey;

  /// Whether the footer is pinned for [maxHeight] at [textScaler].
  static bool pinsFooter({
    required double maxHeight,
    required TextScaler textScaler,
    double minPinnedHeight = 440,
  }) {
    final scale = textScaler.scale(16) / 16;
    return maxHeight >= minPinnedHeight * (scale < 1 ? 1 : scale);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(builder: (context, constraints) {
      final pinned = pinsFooter(
        maxHeight: constraints.maxHeight,
        textScaler: scaler,
        minPinnedHeight: minPinnedHeight,
      );
      if (pinned) {
        return Column(children: [
          if (header != null) header!,
          Expanded(
            child: SingleChildScrollView(
              key: scrollKey,
              padding: bodyPadding,
              child: body,
            ),
          ),
          footer,
        ]);
      }
      return SingleChildScrollView(
        key: scrollKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (header != null) header!,
          Padding(padding: bodyPadding, child: body),
          footer,
        ]),
      );
    });
  }
}
