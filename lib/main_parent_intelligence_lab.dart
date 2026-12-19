import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'core/config/build_flags.dart';
import 'dev/parent_intelligence/parent_intelligence_screen.dart';
import 'dev/parent_intelligence/parent_lab_storage.dart';
import 'l10n/app_localizations.dart';
import 'services/local_preferences_service.dart';
import 'services/onboarding_profile_service.dart';
import 'shared/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!BuildFlags.parentAndroidLab ||
      kIsWeb ||
      defaultTargetPlatform != TargetPlatform.android) {
    runApp(const ParentLabUnavailable());
    return;
  }
  try {
    final native = await PackageInfo.fromPlatform();
    await ParentLabStorage().prepare(nativePackageName: native.packageName);
    runApp(const ParentIntelligenceLabApp());
  } catch (_) {
    // No raw identity, storage values, exception details or learner data logged.
    runApp(const ParentLabUnavailable());
  }
}

class ParentLabUnavailable extends StatelessWidget {
  const ParentLabUnavailable({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: Scaffold(
            appBar: AppBar(title: const Text('MI Parent Lab 03')),
            body: const SafeArea(
                child: SingleChildScrollView(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'Lab unavailable: build identity or synthetic storage is '
                        'unsupported. Existing data was preserved. No reset was attempted.')))),
      );
}

class ParentIntelligenceLabApp extends StatefulWidget {
  const ParentIntelligenceLabApp({super.key});
  @override
  State<ParentIntelligenceLabApp> createState() => _LabAppState();
}

class _LabAppState extends State<ParentIntelligenceLabApp> {
  late final GoRouter router = GoRouter(
      initialLocation: '/lab',
      routes: [
        for (final path in ['/lab', '/profile', '/help/parent-teacher-tools'])
          GoRoute(path: path, builder: (_, __) => const _LabHome()),
        GoRoute(
            path: parentIntelligenceLocation,
            builder: (_, __) => const ParentIntelligenceScreen()),
      ],
      errorBuilder: (_, __) => const _LabHome());

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !BuildFlags.parentAndroidLab
      ? const ParentLabUnavailable()
      : MaterialApp.router(
          title: 'MI Parent Lab 03',
          routerConfig: router,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate
          ],
          supportedLocales: const [Locale('en')],
        );
}

class _LabHome extends StatefulWidget {
  const _LabHome();
  @override
  State<_LabHome> createState() => _LabHomeState();
}

class _LabHomeState extends State<_LabHome> {
  final pin = TextEditingController();
  String? error;
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final access = LocalPreferencesService.instance;
    if (!access.parentToolsEnabled.value) {
      setState(
          () => error = 'Enable the existing lab Parent/Teacher tools first.');
      return;
    }
    if (!access.hasParentPin) {
      final created = await access.setParentPin(pin.text);
      if (!mounted) return;
      if (!created) {
        setState(() => error = 'Choose exactly four digits.');
        return;
      }
      access.grantParentToolsAfterPinCreation();
    } else if (!access.unlockParentTools(pin.text)) {
      setState(() => error = 'PIN not recognised.');
      return;
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    pin.clear();
    if (mounted) {
      setState(() => error = null);
      context.push(parentIntelligenceLocation);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            toolbarHeight:
                MediaQuery.textScalerOf(context).scale(18) > 27 ? 112 : 72,
            title: Text('MI Parent Lab 03',
                maxLines: 2, style: Theme.of(context).textTheme.titleLarge),
            actions: [
              IconButton(
                  tooltip: 'Exit lab',
                  onPressed: SystemNavigator.pop,
                  icon: const Icon(Icons.close))
            ]),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(20), children: [
          Text('Synthetic profiles and disposable data only',
              style: Theme.of(context).textTheme.titleLarge),
          const Text(
              'Ada, Ben, Cy, Dee and Eve are fixtures. No real learner records or '
              'private books are used.'),
          const Text(
              'Educator review pending. Local roles and the shared PIN do not '
              'establish an authenticated parental relationship.'),
          const SizedBox(height: 16),
          ValueListenableBuilder<String?>(
              valueListenable: OnboardingProfileService.instance.userType,
              builder: (_, role, __) => DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(
                        labelText: 'Synthetic onboarding role'),
                    items: [
                      for (final r in ['student', 'parent', 'teacher'])
                        DropdownMenuItem(value: r, child: Text(r))
                    ],
                    onChanged: (r) {
                      if (r != null) {
                        OnboardingProfileService.instance.setUserType(r);
                      }
                    },
                  )),
          ValueListenableBuilder<bool>(
              valueListenable:
                  LocalPreferencesService.instance.parentToolsEnabled,
              builder: (_, enabled, __) => SwitchListTile(
                  title: const Text('Enable lab Parent/Teacher tools'),
                  value: enabled,
                  onChanged:
                      LocalPreferencesService.instance.setParentToolsEnabled)),
          TextField(
              controller: pin,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                  labelText: LocalPreferencesService.instance.hasParentPin
                      ? 'Enter your disposable lab PIN'
                      : 'Create a 4-digit disposable lab PIN',
                  errorText: error)),
          FilledButton(
              key: const Key('labPinAction'),
              onPressed: _open,
              child: Text(LocalPreferencesService.instance.hasParentPin
                  ? 'Unlock and open parent preview'
                  : 'Create lab PIN and open preview')),
          TextButton(
              onPressed: () {
                LocalPreferencesService.instance.clearSessionAccess();
                setState(() => error = 'Lab access locked.');
              },
              child: const Text('Lock lab access')),
          const Text(
              'Expected fixtures: Ada — 2 completed sessions, 5 recorded answers, '
              '3 correct. Ben — 0 completed sessions, 1 recorded answer, 0 correct; '
              'one unfinished checkpoint at 1 of 3 steps. Cy — 1 completed '
              'coordinates session, 2 recorded answers, 1 correct. Dee and Eve — '
              'one unfinished algebra checkpoint each (sequences; simplifying and '
              'substitution), with no parent guide expected.'),
          const Text(
              'Restart keeps these synthetic records and the PIN, but requires unlocking again. '
              'There is no reset, import, account sign-in or production navigation.'),
        ])),
      );
}
