import 'package:flutter/material.dart';

import '../../app/safe_navigation.dart';
import '../../services/curriculum_service.dart';
import '../../shared/responsive/app_breakpoints.dart';
import '../../shared/theme/app_theme.dart';

class CurriculumSettingsScreen extends StatefulWidget {
  const CurriculumSettingsScreen({super.key});

  @override
  State<CurriculumSettingsScreen> createState() =>
      _CurriculumSettingsScreenState();
}

class _CurriculumSettingsScreenState extends State<CurriculumSettingsScreen> {
  // MI-PRODUCT-06: start from, and save to, the learner's saved stage
  // (CurriculumService) instead of a fixed KS2. Learning Mode is unchanged.
  // MI-PRODUCT-09 (OB-5): also follow the saved stage while open, so the
  // selected state (visual and semantic) always matches what is stored.
  String _selectedStage = CurriculumService.instance.stage;
  String _selectedMode = 'School Support';

  @override
  void initState() {
    super.initState();
    CurriculumService.instance.notifier.addListener(_onSavedStageChanged);
  }

  @override
  void dispose() {
    CurriculumService.instance.notifier.removeListener(_onSavedStageChanged);
    super.dispose();
  }

  void _onSavedStageChanged() {
    final saved = CurriculumService.instance.stage;
    if (mounted && saved != _selectedStage) {
      setState(() => _selectedStage = saved);
    }
  }

  static const List<String> _stages = ['KS2', 'KS3', 'KS4', 'KS5'];
  static const List<(String, String)> _modes = [
    ('School Support', 'Follow your school curriculum'),
    ('Exam Prep', 'Focus on exam-style questions'),
    ('Self-Directed', 'Explore topics at your own pace'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back, color: colors.primaryText),
          onPressed: () => popOrGo(context, '/profile'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Curriculum Settings',
              style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w700),
            ),
            Text(
              'Tailor content to your learning level',
              style: TextStyle(color: colors.secondaryText, fontSize: 12),
            ),
          ],
        ),
      ),
      // MI-PRODUCT-09 (OB-6): content starts at the top (no vertical
      // centring of short content) and both cards share one width: the
      // full width on phones, the app's capped reading width on tablets.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxWidth: AppResponsive.contentMaxWidth(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionCard(
                    colors: colors,
                    title: 'Key Stage',
                    subtitle: 'Select your current school stage',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _stages.map((stage) {
                        final selected = _selectedStage == stage;
                        // MI-PRODUCT-09 (OB-5): a focusable button that
                        // reports its selected state, one of a mutually
                        // exclusive group; at least 48 x 48 dp.
                        return Semantics(
                          key: ValueKey('curriculumSettingsStage-$stage'),
                          container: true,
                          button: true,
                          selected: selected,
                          inMutuallyExclusiveGroup: true,
                          child: Material(
                            color: colors.cardSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color:
                                    selected ? colors.accent : colors.divider,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: InkWell(
                              customBorder: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              onTap: () {
                                setState(() => _selectedStage = stage);
                                CurriculumService.instance
                                    .select(stage.toLowerCase());
                              },
                              child: Container(
                                constraints: const BoxConstraints(
                                    minWidth: 48, minHeight: 48),
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                child: Text(
                                  stage,
                                  style: TextStyle(
                                    color: selected
                                        ? colors.accent
                                        : colors.secondaryText,
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _sectionCard(
                    colors: colors,
                    title: 'Learning Mode',
                    subtitle: 'How would you like to learn?',
                    child: Column(
                      children: _modes.map(((String, String) m) {
                        final selected = _selectedMode == m.$1;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          // MI-PRODUCT-09 (OB-5): same selected semantics
                          // as the stage buttons (the check icon is silent).
                          child: Semantics(
                            container: true,
                            button: true,
                            selected: selected,
                            inMutuallyExclusiveGroup: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() => _selectedMode = m.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: colors.cardSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        selected ? colors.accent : colors.divider,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.$1,
                                            style: TextStyle(
                                              color: selected
                                                  ? colors.accent
                                                  : colors.primaryText,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            m.$2,
                                            style: TextStyle(
                                              color: colors.secondaryText,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      Icon(Icons.check_circle,
                                          color: colors.accent, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard(
      {required AppSemanticColors colors,
      required String title,
      required String subtitle,
      required Widget child}) {
    return Container(
      key: ValueKey('curriculumSettingsSection-$title'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: TextStyle(color: colors.secondaryText, fontSize: 13)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
