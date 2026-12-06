import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// GCSE-C1E: primary-button contrast regression (WCAG 2.2 AA).
///
/// Before C1E, white text on the brand blue 0xFF3D7EFF was 3.73:1 in both
/// themes. Every value here is read from the real ThemeData, so a future
/// token change that drops below the thresholds fails this test.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// [overlay] composited over the opaque [base].
Color over(Color overlay, Color base) => Color.alphaBlend(overlay, base);

void main() {
  const normalText = 4.5; // WCAG 1.4.3, text under 18.66 px bold / 24 px.
  const nonText = 3.0; // WCAG 1.4.11, UI component boundaries and states.

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    final c = theme.extension<AppSemanticColors>()!;
    group('$name theme', () {
      test('the brand blue is no longer paired with white below 4.5:1', () {
        expect(contrast(c.primaryAction, c.onPrimaryAction),
            greaterThanOrEqualTo(normalText));
        expect(theme.colorScheme.primary, c.primaryAction);
        expect(theme.colorScheme.onPrimary, c.onPrimaryAction);
      });

      for (final (kind, style) in [
        ('FilledButton', theme.filledButtonTheme.style!),
        ('ElevatedButton', theme.elevatedButtonTheme.style!),
      ]) {
        test('$kind: enabled, hovered, focused and pressed text ≥ 4.5:1', () {
          for (final states in [
            <WidgetState>{},
            {WidgetState.hovered},
            {WidgetState.focused},
            {WidgetState.pressed},
            {WidgetState.pressed, WidgetState.hovered, WidgetState.focused},
          ]) {
            final bg = style.backgroundColor!.resolve(states)!;
            final fg = style.foregroundColor!.resolve(states)!;
            final overlay = style.overlayColor?.resolve(states);
            final fill = overlay == null ? bg : over(overlay, bg);
            expect(contrast(fill, fg), greaterThanOrEqualTo(normalText),
                reason: '$kind $states');
          }
        });

        test('$kind: visible focus ring, none otherwise', () {
          final ring = style.side!.resolve({WidgetState.focused})!;
          expect(ring.width, greaterThanOrEqualTo(2));
          // The ring must stand out from the page and from the button.
          expect(contrast(ring.color, c.background),
              greaterThanOrEqualTo(nonText));
          expect(style.side!.resolve(<WidgetState>{}), isNull);
          expect(
              style.side!
                  .resolve({WidgetState.focused, WidgetState.disabled}),
              isNull);
        });

        test('$kind: disabled colours unchanged (WCAG exempts inactive '
            'controls)', () {
          final d = {WidgetState.disabled};
          expect(style.backgroundColor!.resolve(d), c.divider);
          expect(style.foregroundColor!.resolve(d), c.tertiaryText);
        });
      }

      test('primaryAction as text on the page surfaces', () {
        expect(contrast(c.primaryAction, c.background),
            greaterThanOrEqualTo(normalText));
        expect(contrast(c.primaryAction, c.elevatedSurface),
            greaterThanOrEqualTo(normalText));
        // Dark cards were 4.30:1 before C1E and are unchanged (the blue is
        // kept in dark); light cards improve from 3.30:1.
        expect(contrast(c.primaryAction, c.cardSurface),
            greaterThanOrEqualTo(name == 'dark' ? 4.29 : normalText));
      });

      test('onPrimaryAction on accent selections ≥ 4.5:1', () {
        expect(contrast(c.onPrimaryAction, c.accent),
            greaterThanOrEqualTo(normalText));
      });
    });
  }

  test('before/after values recorded in the C1E report', () {
    const brand = Color(0xFF3D7EFF);
    expect(contrast(Colors.white, brand), closeTo(3.73, 0.01));
    final light = AppTheme.light().extension<AppSemanticColors>()!;
    final dark = AppTheme.dark().extension<AppSemanticColors>()!;
    expect(light.primaryAction, const Color(0xFF0053FA));
    expect(contrast(light.onPrimaryAction, light.primaryAction),
        closeTo(5.80, 0.01));
    expect(dark.primaryAction, brand, reason: 'dark keeps the brand blue');
    expect(contrast(dark.onPrimaryAction, dark.primaryAction),
        closeTo(5.05, 0.01));
  });
}
