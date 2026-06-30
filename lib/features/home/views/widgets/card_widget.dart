import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/core/helper/app_router.dart';

import '../../cubit/projects/projects_cubit.dart';
import '../../data/model/project_model.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  const ProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final total = project.tasksCount ?? 0;

    return GestureDetector(
      onTap: () async {
        // Keep a reference to the cubit *before* the await — `context` can
        // become invalid while the details screen is open.
        final projectsCubit = context.read<ProjectsCubit>();
        await GoRouter.of(context).push(AppRouter.kProjectDetails, extra: project);
        // Whenever we come back from Project Details (e.g. after adding,
        // completing, or deleting a task there), refresh the projects list
        // so things like the task count on this card stay accurate.
        projectsCubit.getProjects();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EDFC), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.title ?? '',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$total tasks',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}