import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurriculumService {
  CurriculumService._() {
    init();
  }

  static final CurriculumService instance = CurriculumService._();

  static const _key = 'selected_curriculum';

  final ValueNotifier<String> notifier = ValueNotifier<String>('ks2');

  String get current => notifier.value;

  Future<void>? _loading;
  bool _selectedDuringLoad = false;

  /// Loads the saved learner stage (the authoritative `selected_curriculum`).
  /// Idempotent. App bootstrap awaits it (MI-PRODUCT-06), so after a restart
  /// no screen reads the `ks2` default before the saved stage is in place.
  Future<void> init() => _loading ??= _loadSaved();

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    // A stage chosen while the load was in flight is newer than the stored one.
    if (saved != null && !_selectedDuringLoad) notifier.value = saved;
  }

  /// Test seam: forget the loaded stage, as after an app restart.
  @visibleForTesting
  void debugResetForRestart() {
    _loading = null;
    _selectedDuringLoad = false;
    notifier.value = 'ks2';
  }

  Future<void> select(String curriculum) async {
    _selectedDuringLoad = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, curriculum);
    notifier.value = curriculum;
  }

  // Maps stored key → practice stage label used by PracticeScreen / pack paths.
  String get stage => current.toUpperCase(); // ks2 → KS2, etc.
}
