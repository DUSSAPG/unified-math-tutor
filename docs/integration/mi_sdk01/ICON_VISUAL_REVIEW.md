# MI-SDK-01 icon visual review: lucide_icons 0.257.0 → lucide_icons_flutter 3.1.24

**Why.** Flutter 3.47 makes `IconData` a `final` class. `lucide_icons` 0.257.0 subclasses it (`LucideIconData`), so the app cannot compile on 3.47. `lucide_icons_flutter` 3.1.24 declares plain `const IconData(...)`.

**What changed in the app.** One pubspec line and 28 import lines (25 in `lib/`, 3 in `test/`). Every `LucideIcons.<name>` reference is unchanged.

**What changed on screen.** Each name now draws from the successor's font. The test `test/lucide_icon_migration_test.dart` pins:
- the 55 names the app uses;
- each name's new code point;
- the font (`Lucide`, from package `lucide_icons_flutter`);
- the fact that all 55 glyphs stay distinct;
- the fact that no name is deprecated.

## Host comparison sheet

![Comparison of 55 icons](lucide_icon_comparison.png)

`lucide_icon_comparison.png` was rendered on the host with Flutter 3.41.2, using the real fonts:
- **left:** the 0.257.0 font, drawn by code point;
- **right:** the successor, drawn through the app's own `LucideIcons` constant.

To regenerate it:

```
flutter test tool/visual/lucide_icon_comparison_test.dart \
  --dart-define=LUCIDE_OLD_TTF=<pub-cache>/hosted/pub.dev/lucide_icons-0.257.0/assets/lucide.ttf
```

**Host observations, 2026-12-08, engineering view (not an acceptance):**
- Every icon depicts the same concept, and stroke weight and proportions match.
- **Visibly redrawn:**
  - **6 bot**: the old robot head has a top antenna stem; the new one is a compact head with side ears;
  - **9 brain**: the new brain has more internal folds;
  - **48 sparkles**: the small accent marks are rearranged (a plus and a small circle).
- **Minor shape refinements:** 1 apple, 2 badgeCheck, 21 goal, 47 sigma.
- **All others:** no difference visible at 36 px.

## Device acceptance checklist (pending, not done)

On the Pixel, in light and dark themes, check each icon where the app shows it. Record any icon whose meaning a learner could misread.

| # | Name | Old code point (0.257.0) | New code point (3.1.24) | Host note | Device: same meaning? |
|---|---|---|---|---|---|
| 1 | `apple` | 0xf12f | 0xe34e (58190) | minor | ☐ |
| 2 | `badgeCheck` | 0xf179 | 0xe241 (57921) | minor | ☐ |
| 3 | `barChart2` | 0xf186 | 0xe068 (57448) |  | ☐ |
| 4 | `bookOpen` | 0xf1b6 | 0xe05f (57439) |  | ☐ |
| 5 | `bookmark` | 0xf1bd | 0xe060 (57440) |  | ☐ |
| 6 | `bot` | 0xf1c0 | 0xe1bb (57787) | redrawn | ☐ |
| 7 | `box` | 0xf1c1 | 0xe061 (57441) |  | ☐ |
| 8 | `boxes` | 0xf1c3 | 0xe2d0 (58064) |  | ☐ |
| 9 | `brain` | 0xf1c6 | 0xe3c6 (58310) | redrawn | ☐ |
| 10 | `calculator` | 0xf1d1 | 0xe1bc (57788) |  | ☐ |
| 11 | `car` | 0xf1e5 | 0xe1d5 (57813) |  | ☐ |
| 12 | `clipboardList` | 0xf21c | 0xe086 (57478) |  | ☐ |
| 13 | `clock` | 0xf221 | 0xe087 (57479) |  | ☐ |
| 14 | `compass` | 0xf249 | 0xe09b (57499) |  | ☐ |
| 15 | `divide` | 0xf27c | 0xe0b0 (57520) |  | ☐ |
| 16 | `eye` | 0xf29c | 0xe0ba (57530) |  | ☐ |
| 17 | `eyeOff` | 0xf29d | 0xe0bb (57531) |  | ☐ |
| 18 | `flame` | 0xf2e9 | 0xe0d2 (57554) |  | ☐ |
| 19 | `flaskConical` | 0xf2ec | 0xe0d5 (57557) |  | ☐ |
| 20 | `functionSquare` | 0xf31f | 0xe22d (57901) |  | ☐ |
| 21 | `goal` | 0xf33c | 0xe4a5 (58533) | minor | ☐ |
| 22 | `graduationCap` | 0xf33e | 0xe234 (57908) |  | ☐ |
| 23 | `grid` | 0xf340 | 0xe0e9 (57577) |  | ☐ |
| 24 | `gripVertical` | 0xf343 | 0xe0eb (57579) |  | ☐ |
| 25 | `hash` | 0xf34a | 0xe0ef (57583) |  | ☐ |
| 26 | `heart` | 0xf354 | 0xe0f2 (57586) |  | ☐ |
| 27 | `helpCircle` | 0xf359 | 0xe082 (57474) |  | ☐ |
| 28 | `home` | 0xf35e | 0xe0f5 (57589) |  | ☐ |
| 29 | `layoutGrid` | 0xf38a | 0xe0ff (57599) |  | ☐ |
| 30 | `lightbulb` | 0xf394 | 0xe1c2 (57794) |  | ☐ |
| 31 | `link2` | 0xf398 | 0xe103 (57603) |  | ☐ |
| 32 | `messageCircle` | 0xf3cd | 0xe116 (57622) |  | ☐ |
| 33 | `moreHorizontal` | 0xf3ed | 0xe0b6 (57526) |  | ☐ |
| 34 | `move` | 0xf3f5 | 0xe121 (57633) |  | ☐ |
| 35 | `moveDiagonal` | 0xf3f7 | 0xe1c4 (57796) |  | ☐ |
| 36 | `moveHorizontal` | 0xf3fc | 0xe1c6 (57798) |  | ☐ |
| 37 | `pieChart` | 0xf44b | 0xe06b (57451) |  | ☐ |
| 38 | `plane` | 0xf454 | 0xe1de (57822) |  | ☐ |
| 39 | `planeLanding` | 0xf455 | 0xe3cd (58317) |  | ☐ |
| 40 | `puzzle` | 0xf46d | 0xe29c (58012) |  | ☐ |
| 41 | `rotateCw` | 0xf492 | 0xe149 (57673) |  | ☐ |
| 42 | `scale` | 0xf49f | 0xe212 (57874) |  | ☐ |
| 43 | `search` | 0xf4ad | 0xe151 (57681) |  | ☐ |
| 44 | `settings` | 0xf4b9 | 0xe154 (57684) |  | ☐ |
| 45 | `shield` | 0xf4bf | 0xe158 (57688) |  | ☐ |
| 46 | `shuffle` | 0xf4cd | 0xe15e (57694) |  | ☐ |
| 47 | `sigma` | 0xf4ce | 0xe201 (57857) | minor | ☐ |
| 48 | `sparkles` | 0xf4e8 | 0xe412 (58386) | redrawn | ☐ |
| 49 | `sun` | 0xf50f | 0xe178 (57720) |  | ☐ |
| 50 | `target` | 0xf528 | 0xe180 (57728) |  | ☐ |
| 51 | `trendingDown` | 0xf54b | 0xe190 (57744) |  | ☐ |
| 52 | `trendingUp` | 0xf54c | 0xe191 (57745) |  | ☐ |
| 53 | `users` | 0xf574 | 0xe1a4 (57764) |  | ☐ |
| 54 | `wand2` | 0xf58d | 0xe357 (58199) |  | ☐ |
| 55 | `zap` | 0xf5a3 | 0xe1b4 (57780) |  | ☐ |
