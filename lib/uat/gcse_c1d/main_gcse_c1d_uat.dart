// GCSE-C1D isolated UAT entry point. Never the production entry point:
// production builds compile lib/main.dart (scripts/release_build_gate.py),
// which imports nothing under lib/uat/.
//
// Build (debug, separate application identity, see
// docs/learning_architecture/GCSE_C1D_ISOLATED_UAT_ASSEMBLY.md):
//
//   flutter build apk --debug --dart-define=ENV=uat \
//     -t lib/uat/gcse_c1d/main_gcse_c1d_uat.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/bootstrap.dart';
import '../../services/lesson_availability_service.dart';
import '../../services/lesson_catalog_service.dart';
import 'gcse_c1d_assembly.dart';
import 'gcse_c1d_uat_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final environment = resolveLessonBuildEnvironment();
  if (environment != LessonBuildEnvironment.uat) {
    // Fail closed: nothing is installed, nothing is shown.
    runApp(const GcseC1dNotUatApp());
    return;
  }
  final (catalog, availability) =
      gcseC1dServices(parent: rootBundle, environment: environment);
  LessonCatalogService.instance = catalog;
  LessonAvailabilityService.instance = availability;
  final ready = AppBootstrap.ensureStarted();
  runApp(GcseC1dUatApp(
    router: gcseC1dUatRouter(catalog: catalog, availability: availability),
    ready: ready,
  ));
}

/// Shown when this entry point is built for any environment but UAT.
class GcseC1dNotUatApp extends StatelessWidget {
  const GcseC1dNotUatApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'This review entry point runs only in a UAT build.',
                key: Key('gcseC1dNotUat'),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
}
