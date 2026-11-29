import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/resource_list_screen.dart';

/// Public list of experiences.
class ExperienceListScreen extends StatelessWidget {
  const ExperienceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResourceListScreen<Experience>(
      title: 'Experiences',
      emptyMessage: 'No experiences found.',
      load: (api) => api.getExperiences(),
      titleOf: (e) => e.title,
      subtitleOf: (e) =>
          '${e.categoryDisplay} | ${e.startedAt} to ${e.endedAt ?? 'now'}\n'
          '${e.description}',
      detailBuilder: (e) => ExperienceDetailScreen(experience: e),
      formBuilder: (_) => const ExperienceFormPage(),
    );
  }
}
