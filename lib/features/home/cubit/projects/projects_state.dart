part of 'projects_cubit.dart';

@immutable
sealed class ProjectsState {}

final class ProjectsInitialState extends ProjectsState {}

final class ProjectsLoadingState extends ProjectsState {}

final class ProjectsSuccessState extends ProjectsState {
  final List<ProjectModel> projects;
  ProjectsSuccessState(this.projects);
}

final class ProjectCreateSuccessState extends ProjectsState {
  final ProjectModel project;
  ProjectCreateSuccessState(this.project);
}

final class ProjectUpdateSuccessState extends ProjectsState {
  final ProjectModel project;
  ProjectUpdateSuccessState(this.project);
}

final class ProjectDeleteSuccessState extends ProjectsState {}

final class ProjectsFailureState extends ProjectsState {
  final String error;
  ProjectsFailureState(this.error);
}
