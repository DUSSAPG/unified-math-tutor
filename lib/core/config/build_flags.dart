import 'package:flutter/foundation.dart';
import 'env.dart';

class BuildFlags {
  static bool get enableDevUi => Env.isUat || (Env.isDev && !kReleaseMode);
  static const bool _enableAllLocales =
      bool.fromEnvironment('ENABLE_ALL_LOCALES', defaultValue: false);
  static const bool enableChPacks =
      bool.fromEnvironment('ENABLE_CH_PACKS', defaultValue: false);

  /// Flight Path Lab 3D prototype route. Off by default; UAT review only.
  static const bool flightPath3dPrototype =
      bool.fromEnvironment('FLIGHT_PATH_3D_PROTOTYPE', defaultValue: false);

  /// Developer-only route and Interactive Labs entry for the 3D prototype
  /// (MI-INT-02C). Needs the prototype flag AND a debug or profile build, so
  /// a release build never has it, whatever the flag. Build mode is the
  /// development/testing gate because ENV=dev and ENV=uat also enable
  /// lessons pending review; device test builds keep ENV=prod. A compile-time
  /// constant, so builds without it tree-shake the route, the entry and the
  /// renderer.
  static const bool flightPath3dDevEntry =
      flightPath3dPrototype && !kReleaseMode;

  /// The rule behind [flightPath3dDevEntry], for tests.
  static bool flightPath3dDevEntryAllowed({
    required bool prototypeFlag,
    required bool releaseMode,
  }) =>
      prototypeFlag && !releaseMode;

  /// MI-CURR-04 developer viewer for the MI-CURR-03 curriculum candidate
  /// package. Off by default; needs the explicit opt-in define AND a debug or
  /// profile build, so release builds never register the route or the entry.
  /// Content is pending educator review: never learner navigation.
  static const bool curriculumCandidateViewerFlag =
      bool.fromEnvironment('MI_CURR_CANDIDATE_VIEWER', defaultValue: false);
  static const bool curriculumCandidateViewer =
      curriculumCandidateViewerFlag && !kReleaseMode;

  /// The rule behind [curriculumCandidateViewer], for tests.
  static bool curriculumCandidateViewerAllowed({
    required bool optInFlag,
    required bool releaseMode,
  }) =>
      optInFlag && !releaseMode;

  /// MI-PARENT-02: debug + exact dev environment + explicit opt-in only.
  static const bool parentIntelligencePilotFlag =
      bool.fromEnvironment('MI_PARENT_PILOT', defaultValue: false);
  static const bool parentIntelligencePilot = kDebugMode &&
      parentIntelligencePilotFlag &&
      String.fromEnvironment('ENV', defaultValue: 'dev') == 'dev';

  static bool parentIntelligencePilotAllowed({
    required bool debugMode,
    required bool optInFlag,
    required String environment,
  }) =>
      debugMode && optInFlag && environment == 'dev';

  static const bool parentAndroidLab = parentIntelligencePilot &&
      bool.fromEnvironment('MI_PARENT_ANDROID_LAB', defaultValue: false);

  static bool get enableAllLocales => _enableAllLocales;
  static bool get enableUatLocales => Env.isUat && _enableAllLocales;
}
