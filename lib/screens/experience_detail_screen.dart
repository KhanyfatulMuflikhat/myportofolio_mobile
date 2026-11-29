import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/resource_detail_screen.dart';

/// Shows every attribute of one [Experience].
class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final e = experience;
    return ResourceDetailScreen(
      title: e.title,
      imageUrl: e.thumbnail,
      fields: {
        'Title': e.title,
        'Category': e.categoryDisplay,
        'Description': e.description,
        'Started': e.startedAt,
        'Ended': e.endedAt ?? 'Still ongoing',
        'Stars': '${e.starCount}',
        'Starred by': e.starredByNames.isEmpty ? '-' : e.starredByNames,
        'Thumbnail': e.thumbnail ?? '-',
      },
      onDelete: (api, token) => api.deleteExperience(e.id!, token: token),
      editBuilder: (_) => ExperienceFormPage(initial: e),
    );
  }
}
