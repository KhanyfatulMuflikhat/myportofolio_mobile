import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/screens/resource_detail_screen.dart';

/// Shows every attribute of one [Achievement].
class AchievementDetailScreen extends StatelessWidget {
  const AchievementDetailScreen({required this.achievement, super.key});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final a = achievement;
    return ResourceDetailScreen(
      title: a.title,
      fields: {
        'Title': a.title,
        'Issuer': a.issuer,
        'Description': a.description,
        'Level': a.levelDisplay,
        'Date achieved': a.dateAchieved,
        'Certificate': a.certificateUrl ?? '-',
        'Stars': '${a.starCount}',
        'Starred by': a.starredByNames.isEmpty ? '-' : a.starredByNames,
      },
      onDelete: (api, token) => api.deleteAchievement(a.id!, token: token),
      editBuilder: (_) => AchievementFormPage(initial: a),
    );
  }
}
