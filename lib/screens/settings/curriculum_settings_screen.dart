import 'package:flutter/material.dart';

import '../../app/safe_navigation.dart';
import '../../services/curriculum_service.dart';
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
  String _selectedStage = CurriculumService.instance.stage;
  String _selectedMode = 'School Support';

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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                        return GestureDetector(
                          key: ValueKey('curriculumSettingsStage-$stage'),
                          onTap: () {
                            setState(() => _selectedStage = stage);
                            CurriculumService.instance
                                .select(stage.toLowerCase());
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: colors.cardSurface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    selected ? colors.accent : colors.divider,
                                width: selected ? 2 : 1,
                              ),
                            ),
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
