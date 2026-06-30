import 'package:dartz/dartz.dart';
import '../model/task_model.dart';

abstract class TasksRepo {
  Future<Either<String, List<TaskModel>>> getTasks({required String projectId});

  Future<Either<String, TaskModel>> createTask({
    required String projectId,
    required String userId,
    required String title,
    String? description,
    String status,
    String priority,
    String? dueDate,
  });

  Future<Either<String, TaskModel>> updateTask({
    required String taskId,
    String? title,
    String? description,
    String? status,
    String? priority,
    String? dueDate,
  });

  Future<Either<String, TaskModel>> markTaskDone({required String taskId});

  Future<Either<String, void>> deleteTask({required String taskId});
}
