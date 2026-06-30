import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import '../../data/model/project_model.dart';
import '../../data/repo/projects_repo.dart';

part 'projects_state.dart';

class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit(this._projectsRepo) : super(ProjectsInitialState());

  final ProjectsRepo _projectsRepo;

  static ProjectsCubit get(context) => BlocProvider.of(context);

  void getProjects() async {
    emit(ProjectsLoadingState());
    final result = await _projectsRepo.getProjects();
    result.fold(
      (error) => emit(ProjectsFailureState(error)),
      (projects) => emit(ProjectsSuccessState(projects)),
    );
  }

  void createProject({
    required String userId,
    required String title,
    String? description,
    String status = 'active',
  }) async {
    emit(ProjectsLoadingState());
    final result = await _projectsRepo.createProject(
      userId: userId,
      title: title,
      description: description,
      status: status,
    );
    await result.fold(
      (error) async => emit(ProjectsFailureState(error)),
      (project) async {
        // Let the UI react (e.g. close the dialog, show a toast) ...
        emit(ProjectCreateSuccessState(project));
        // ... then refresh the list so it's reflected on screen. Without
        // this, the screen would be stuck on ProjectCreateSuccessState,
        // which the list view doesn't know how to render.
        getProjects();
      },
    );
  }

  void updateProject({
    required String projectId,
    String? title,
    String? description,
    String? status,
  }) async {
    emit(ProjectsLoadingState());
    final result = await _projectsRepo.updateProject(
      projectId: projectId,
      title: title,
      description: description,
      status: status,
    );
    await result.fold(
      (error) async => emit(ProjectsFailureState(error)),
      (project) async {
        emit(ProjectUpdateSuccessState(project));
        getProjects();
      },
    );
  }

  void deleteProject({required String projectId}) async {
    emit(ProjectsLoadingState());
    final result = await _projectsRepo.deleteProject(projectId: projectId);
    await result.fold(
      (error) async => emit(ProjectsFailureState(error)),
      (_) async {
        emit(ProjectDeleteSuccessState());
        getProjects();
      },
    );
  }
}
