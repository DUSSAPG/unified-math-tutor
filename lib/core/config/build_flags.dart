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

  static bool get enableAllLocales => _enableAllLocales;
  static bool get enableUatLocales => Env.isUat && _enableAllLocales;
}
