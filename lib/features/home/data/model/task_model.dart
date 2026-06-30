// GET    /rest/v1/tasks?project_id=eq.PROJECT_ID&select=*
// POST   /rest/v1/tasks
// PATCH  /rest/v1/tasks?id=eq.TASK_ID
// DELETE /rest/v1/tasks?id=eq.TASK_ID

class TaskModel {
  String? id;
  String? projectId;
  String? userId;
  String? title;
  String? description;
  String? status;     // pending | in_progress | done
  String? priority;   // low | medium | high
  String? dueDate;
  String? createdAt;
  String? updatedAt;

  TaskModel({
    this.id,
    this.projectId,
    this.userId,
    this.title,
    this.description,
    this.status,
    this.priority,
    this.dueDate,
    this.createdAt,
    this.updatedAt,
  });

  // Supabase returns a List
  factory TaskModel.fromList(List<dynamic> list) {
    return TaskModel.fromJson(list.first);
  }

  static List<TaskModel> listFromJson(List<dynamic> list) {
    return list.map((e) => TaskModel.fromJson(e)).toList();
  }

  TaskModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    projectId = json['project_id'];
    userId = json['user_id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    priority = json['priority'];
    dueDate = json['due_date'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['project_id'] = projectId;
    data['user_id'] = userId;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['priority'] = priority;
    data['due_date'] = dueDate;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }

  bool get isDone => status == 'done';
  bool get isInProgress => status == 'in_progress';
  bool get isPending => status == 'pending';
  bool get isHighPriority => priority == 'high';
  bool get isMediumPriority => priority == 'medium';
  bool get isLowPriority => priority == 'low';
}
