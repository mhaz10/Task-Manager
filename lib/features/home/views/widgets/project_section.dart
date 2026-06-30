import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/text_styles.dart';
import '../../cubit/projects/projects_cubit.dart';
import '../../data/model/project_model.dart';
import 'card_widget.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('Your projects', style: TextStyles.textStyle16),
        ),
        const SizedBox(height: 12),
        BlocBuilder<ProjectsCubit, ProjectsState>(
          builder: (context, state) {
            if (state is ProjectsLoadingState) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: Color(0xFF6487E3)),
                ),
              );
            }

            if (state is ProjectsFailureState) {
              return Center(
                child: Text(state.error, style: const TextStyle(color: Colors.red)),
              );
            }

            if (state is ProjectsSuccessState) {
              if (state.projects.isEmpty) {
                return _EmptyState();
              }
              return Column(
                children: state.projects
                    .map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ProjectCard(project: p),
                ))
                    .toList(),
              );
            }

            return const SizedBox();
          },
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.folder_open_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('No projects yet', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('Create your first project to get started', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}