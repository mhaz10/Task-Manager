import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/features/home/views/widgets/home_view_body.dart';
import '../../../../core/cache/cache_data.dart';
import '../cubit/projects/projects_cubit.dart';
import '../data/repo/projects_repo_implementation.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectsCubit(ProjectsRepoImplementation())..getProjects(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FF),
        body: SafeArea(
          child: HomeViewBody(),
        ),
      ),
    );
  }
}
