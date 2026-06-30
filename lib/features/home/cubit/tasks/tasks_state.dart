part of 'tasks_cubit.dart';

@immutable
sealed class TasksState {}

final class TasksInitialState extends TasksState {}

final class TasksLoadingState extends TasksState {}

final class TasksSuccessState extends TasksState {
  final List<TaskModel> tasks;
  TasksSuccessState(this.tasks);
}

final class TaskCreateSuccessState extends TasksState {
  final TaskModel task;
  TaskCreateSuccessState(this.task);
}

final class TaskUpdateSuccessState extends TasksState {
  final TaskModel task;
  TaskUpdateSuccessState(this.task);
}

final class TaskMarkDoneSuccessState extends TasksState {
  final TaskModel task;
  TaskMarkDoneSuccessState(this.task);
}

final class TaskDeleteSuccessState extends TasksState {}

final class TasksFailureState extends TasksState {
  final String error;
  TasksFailureState(this.error);
}
