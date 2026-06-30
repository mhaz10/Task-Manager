import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../data/model/task_model.dart';
import '../../data/repo/tasks_repo.dart';

part 'tasks_state.dart';

class TasksCubit extends Cubit<TasksState> {
  TasksCubit(this._tasksRepo) : super(TasksInitialState());

  final TasksRepo _tasksRepo;

  static TasksCubit get(context) => BlocProvider.of(context);

  void getTasks({required String projectId}) async {
    emit(TasksLoadingState());
    final result = await _tasksRepo.getTasks(projectId: projectId);
    result.fold(
      (error) => emit(TasksFailureState(error)),
      (tasks) => emit(TasksSuccessState(tasks)),
    );
  }

  void createTask({
    required String projectId,
    required String userId,
    required String title,
    String? description,
    String status = 'pending',
    String priority = 'medium',
    String? dueDate,
  }) async {
    emit(TasksLoadingState());
    final result = await _tasksRepo.createTask(
      projectId: projectId,
      userId: userId,
      title: title,
      description: description,
      status: status,
      priority: priority,
      dueDate: dueDate,
    );
    await result.fold(
      (error) async => emit(TasksFailureState(error)),
      (task) async {
        emit(TaskCreateSuccessState(task));
        // Refresh so the new task shows up in the list immediately.
        getTasks(projectId: projectId);
      },
    );
  }

  void updateTask({
    required String projectId,
    required String taskId,
    String? title,
    String? description,
    String? status,
    String? priority,
    String? dueDate,
  }) async {
    emit(TasksLoadingState());
    final result = await _tasksRepo.updateTask(
      taskId: taskId,
      title: title,
      description: description,
      status: status,
      priority: priority,
      dueDate: dueDate,
    );
    await result.fold(
      (error) async => emit(TasksFailureState(error)),
      (task) async {
        emit(TaskUpdateSuccessState(task));
        getTasks(projectId: projectId);
      },
    );
  }

  void markTaskDone({required String projectId, required String taskId}) async {
    emit(TasksLoadingState());
    final result = await _tasksRepo.markTaskDone(taskId: taskId);
    await result.fold(
      (error) async => emit(TasksFailureState(error)),
      (task) async {
        emit(TaskMarkDoneSuccessState(task));
        getTasks(projectId: projectId);
      },
    );
  }

  void deleteTask({required String projectId, required String taskId}) async {
    emit(TasksLoadingState());
    final result = await _tasksRepo.deleteTask(taskId: taskId);
    await result.fold(
      (error) async => emit(TasksFailureState(error)),
      (_) async {
        emit(TaskDeleteSuccessState());
        getTasks(projectId: projectId);
      },
    );
  }
}
