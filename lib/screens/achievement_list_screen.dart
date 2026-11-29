import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/screens/achievement_detail_screen.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/screens/resource_list_screen.dart';

/// Public list of achievements.
class AchievementListScreen extends StatelessWidget {
  const AchievementListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResourceListScreen<Achievement>(
      title: 'Achievements',
      emptyMessage: 'No achievements found.',
      load: (api) => api.getAchievements(),
      titleOf: (a) => a.title,
      subtitleOf: (a) =>
          '${a.levelDisplay} | ${a.issuer} | ${a.dateAchieved}\n'
          '${a.description}',
      detailBuilder: (a) => AchievementDetailScreen(achievement: a),
      formBuilder: (_) => const AchievementFormPage(),
    );
  }
}
