import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/features/home/views/widgets/project_details_view_body.dart';
import '../cubit/tasks/tasks_cubit.dart';
import '../data/model/project_model.dart';
import '../data/model/task_model.dart';
import '../data/repo/tasks_repo_implementation.dart';

class ProjectDetailsView extends StatelessWidget {
  final ProjectModel project;
  const ProjectDetailsView({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TasksCubit(TasksRepoImplementation())
        ..getTasks(projectId: project.id!),
      child: ProjectDetailsViewBody(project: project),
    );
  }
}




