import 'package:dartz/dartz.dart';
import '../model/project_model.dart';

abstract class ProjectsRepo {
  Future<Either<String, List<ProjectModel>>> getProjects();

  Future<Either<String, ProjectModel>> createProject({
    required String userId,
    required String title,
    String? description,
    String status,
  });

  Future<Either<String, ProjectModel>> updateProject({
    required String projectId,
    String? title,
    String? description,
    String? status,
  });

  Future<Either<String, void>> deleteProject({required String projectId});
}
