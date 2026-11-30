import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/resource_detail_screen.dart';

/// Shows every attribute of one [Project].
class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return ResourceDetailScreen(
      title: project.title,
      imageUrl: project.projectImageUrl,
      fields: {
        'Title': project.title,
        'Tech stack': project.techStack,
        'Description': project.description,
        'Project URL': project.projectUrl,
      },
      onDelete: (api, token) => api.deleteProject(project.id!, token: token),
      editBuilder: (_) => ProjectFormPage(initial: project),
    );
  }
}
