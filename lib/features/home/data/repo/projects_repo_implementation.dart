import 'package:dartz/dartz.dart';
import '../../../../core/network/api_helper.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/end_points.dart';
import '../model/project_model.dart';
import 'projects_repo.dart';

class ProjectsRepoImplementation implements ProjectsRepo {
  ProjectsRepoImplementation._internal();
  static final ProjectsRepoImplementation _repo = ProjectsRepoImplementation._internal();
  factory ProjectsRepoImplementation() => _repo;

  final ApiHelper _apiHelper = ApiHelper();

  // ── Get All Projects ─────────────────────────────────────────
  @override
  Future<Either<String, List<ProjectModel>>> getProjects() async {
    try {
      ApiResponse response = await _apiHelper.getRequest(
        endPoint: EndPoints.projects,
        isProtected: true,
        queryParams: {
          'select': '*,tasks(count)',
          'order': 'created_at.desc',
        },
      );

      if (response.status) {
        final List<ProjectModel> projects = ProjectModel.listFromJson(response.data);
        return Right(projects);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Create Project ───────────────────────────────────────────
  @override
  Future<Either<String, ProjectModel>> createProject({
    required String userId,
    required String title,
    String? description,
    String status = 'active',
  }) async {
    try {
      ApiResponse response = await _apiHelper.postRequest(
        endPoint: EndPoints.projects,
        isProtected: true,
        data: {
          'user_id': userId,
          'title': title,
          'description': description,
          'status': status,
        },
      );

      if (response.status) {
        final ProjectModel project = ProjectModel.fromList(response.data);
        return Right(project);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Update Project ───────────────────────────────────────────
  @override
  Future<Either<String, ProjectModel>> updateProject({
    required String projectId,
    String? title,
    String? description,
    String? status,
  }) async {
    try {
      final Map<String, dynamic> fields = {};
      if (title != null)       fields['title'] = title;
      if (description != null) fields['description'] = description;
      if (status != null)      fields['status'] = status;

      ApiResponse response = await _apiHelper.patchRequest(
        endPoint: EndPoints.projects,
        isProtected: true,
        queryParams: {'id': 'eq.$projectId'},
        data: fields,
      );

      if (response.status) {
        final ProjectModel project = ProjectModel.fromList(response.data);
        return Right(project);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Delete Project ───────────────────────────────────────────
  @override
  Future<Either<String, void>> deleteProject({required String projectId}) async {
    try {
      ApiResponse response = await _apiHelper.deleteRequest(
        endPoint: EndPoints.projects,
        isProtected: true,
        queryParams: {'id': 'eq.$projectId'},
      );

      if (response.status) {
        return const Right(null);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }
}
