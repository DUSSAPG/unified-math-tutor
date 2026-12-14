import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../app/safe_navigation.dart';
import '../../services/local_preferences_service.dart';
import '../../shared/theme/app_theme.dart';

class ParentTeacherToolsScreen extends StatefulWidget {
  const ParentTeacherToolsScreen({super.key});

  @override
  State<ParentTeacherToolsScreen> createState() =>
      _ParentTeacherToolsScreenState();
}

class _ParentTeacherToolsScreenState extends State<ParentTeacherToolsScreen> {
  final _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _openDestination(String route) async {
    final prefs = LocalPreferencesService.instance;
    final pin = _pinController.text;
    final l10n = AppLocalizations.of(context);
    if (!prefs.hasParentPin) {
      if (!await prefs.setParentPin(pin)) {
        if (mounted) setState(() => _error = l10n.pinMustBeFourDigits);
        return;
      }
      prefs.grantParentToolsAfterPinCreation();
    } else if (!prefs.unlockParentTools(pin)) {
      setState(() => _error = l10n.pinIncorrect);
      return;
    }
    if (mounted) context.push(route);
  }

  Future<void> _resetPin() async {
    final current = TextEditingController();
    final replacement = TextEditingController();
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(l10n.resetParentPin),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: current,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.currentPin),
              ),
              TextField(
                controller: replacement,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.fourDigitPin),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => context.pop(false),
                child:
                    Text(MaterialLocalizations.of(context).cancelButtonLabel)),
            FilledButton(
                onPressed: () => context.pop(true),
                child: Text(l10n.resetLabel)),
          ],
        );
      },
    );
    if (reset != true) return;
    final changed = await LocalPreferencesService.instance
        .resetParentPin(current.text, replacement.text);
    if (!mounted) return;
    setState(() =>
        _error = changed ? null : AppLocalizations.of(context).pinResetFailed);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = LocalPreferencesService.instance;
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => popOrGo(context, '/profile/settings'),
        ),
        title: Text(l10n.parentTeacherTools),
      ),
      // SafeArea: keep the body clear of the camera cut-out and system bars
      // in landscape, as the other Settings screens do (O-5). It only
      // insets; the locked card still sizes to its content.
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ValueListenableBuilder<bool>(
            valueListenable: prefs.parentToolsEnabled,
            builder: (context, enabled, _) {
              if (!enabled) {
                // Scrolls, so a short viewport (keyboard open, landscape)
                // at 2x text can never overflow it (MI-PRODUCT-01).
                return SingleChildScrollView(
                  key: const Key('parentToolsLockedScroll'),
                  child: _InfoCard(
                    title: l10n.unlockParentTools,
                    body: '${l10n.enableParentTools} · ${l10n.settingsTitle}',
                  ),
                );
              }
              return ListView(
                children: [
                  _InfoCard(
                    title: prefs.hasParentPin
                        ? l10n.enterParentPin
                        : l10n.createParentPin,
                    body: l10n.parentPinStorageNotice,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    decoration: InputDecoration(
                      labelText: l10n.fourDigitPin,
                      errorText: _error,
                    ),
                  ),
                  FilledButton(
                    key: const Key('parentToolsPrimaryActionButton'),
                    onPressed: () => _openDestination(
                        '/help/parent-teacher-tools/cheat-sheet'),
                    // The first tap when no PIN exists yet actually creates
                    // and saves it (see _openDestination) before opening the
                    // Cheat Sheet — "Open Cheat Sheet" would misdescribe
                    // that action, so the label matches whichever the tap
                    // is really about to do, same convention the info card
                    // above already uses.
                    child: Text(prefs.hasParentPin
                        ? l10n.openCheatSheet
                        : l10n.createParentPin),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _openDestination(
                        '/help/parent-teacher-tools/family-maths'),
                    child: Text(l10n.familyMathsEntryTitle),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _openDestination('/family-studio'),
                    child: Text(l10n.familyStudioHubTitle),
                  ),
                  if (prefs.hasParentPin)
                    TextButton(
                      onPressed: _resetPin,
                      child: Text(l10n.resetParentPin),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        // Size to the text. In the locked state this card is the screen
        // body itself (bounded height), where the default
        // MainAxisSize.max stretched it to fill the whole screen.
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: colors.primaryText, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(body,
              style: TextStyle(color: colors.secondaryText, height: 1.4)),
        ],
      ),
    );
  }
}
