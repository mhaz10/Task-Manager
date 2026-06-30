import 'package:dartz/dartz.dart';
import '../../../../core/network/api_helper.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/end_points.dart';
import '../model/task_model.dart';
import 'tasks_repo.dart';

class TasksRepoImplementation implements TasksRepo {
  TasksRepoImplementation._internal();
  static final TasksRepoImplementation _repo = TasksRepoImplementation._internal();
  factory TasksRepoImplementation() => _repo;

  final ApiHelper _apiHelper = ApiHelper();

  // ── Get Tasks ────────────────────────────────────────────────
  @override
  Future<Either<String, List<TaskModel>>> getTasks({required String projectId}) async {
    try {
      ApiResponse response = await _apiHelper.getRequest(
        endPoint: EndPoints.tasks,
        isProtected: true,
        queryParams: {
          'project_id': 'eq.$projectId',
          'select': '*',
          'order': 'created_at.desc',
        },
      );

      if (response.status) {
        final List<TaskModel> tasks = TaskModel.listFromJson(response.data);
        return Right(tasks);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Create Task ──────────────────────────────────────────────
  @override
  Future<Either<String, TaskModel>> createTask({
    required String projectId,
    required String userId,
    required String title,
    String? description,
    String status = 'pending',
    String priority = 'medium',
    String? dueDate,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'project_id': projectId,
        'user_id': userId,
        'title': title,
        'status': status,
        'priority': priority,
        if (description != null) 'description': description,
        if (dueDate != null) 'due_date': dueDate,
      };

      ApiResponse response = await _apiHelper.postRequest(
        endPoint: EndPoints.tasks,
        isProtected: true,
        data: data,
      );

      if (response.status) {
        final TaskModel task = TaskModel.fromList(response.data);
        return Right(task);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Update Task ──────────────────────────────────────────────
  @override
  Future<Either<String, TaskModel>> updateTask({
    required String taskId,
    String? title,
    String? description,
    String? status,
    String? priority,
    String? dueDate,
  }) async {
    try {
      final Map<String, dynamic> fields = {};
      if (title != null)       fields['title'] = title;
      if (description != null) fields['description'] = description;
      if (status != null)      fields['status'] = status;
      if (priority != null)    fields['priority'] = priority;
      if (dueDate != null)     fields['due_date'] = dueDate;

      ApiResponse response = await _apiHelper.patchRequest(
        endPoint: EndPoints.tasks,
        isProtected: true,
        queryParams: {'id': 'eq.$taskId'},
        data: fields,
      );

      if (response.status) {
        final TaskModel task = TaskModel.fromList(response.data);
        return Right(task);
      } else {
        return Left(response.message);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ── Mark Task Done ───────────────────────────────────────────
  @override
  Future<Either<String, TaskModel>> markTaskDone({required String taskId}) async {
    return updateTask(taskId: taskId, status: 'done');
  }

  // ── Delete Task ──────────────────────────────────────────────
  @override
  Future<Either<String, void>> deleteTask({required String taskId}) async {
    try {
      ApiResponse response = await _apiHelper.deleteRequest(
        endPoint: EndPoints.tasks,
        isProtected: true,
        queryParams: {'id': 'eq.$taskId'},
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
