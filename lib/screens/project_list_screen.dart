import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/resource_list_screen.dart';

/// Public list of projects.
class ProjectListScreen extends StatelessWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResourceListScreen<Project>(
      title: 'Projects',
      emptyMessage: 'No projects found.',
      load: (api) => api.getProjects(),
      titleOf: (p) => p.title,
      subtitleOf: (p) => '${p.techStack}\n${p.description}',
      detailBuilder: (p) => ProjectDetailScreen(project: p),
      formBuilder: (_) => const ProjectFormPage(),
    );
  }
}
