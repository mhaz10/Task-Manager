// GET   /rest/v1/projects?select=*,tasks(count)
// POST  /rest/v1/projects
// PATCH /rest/v1/projects?id=eq.PROJECT_ID
// DELETE /rest/v1/projects?id=eq.PROJECT_ID

class ProjectModel {
  String? id;
  String? userId;
  String? title;
  String? description;
  String? status;     // active | completed | archived
  int? tasksCount;
  String? createdAt;
  String? updatedAt;

  ProjectModel({
    this.id,
    this.userId,
    this.title,
    this.description,
    this.status,
    this.tasksCount,
    this.createdAt,
    this.updatedAt,
  });

  // Supabase returns a List
  factory ProjectModel.fromList(List<dynamic> list) {
    return ProjectModel.fromJson(list.first);
  }

  static List<ProjectModel> listFromJson(List<dynamic> list) {
    return list.map((e) => ProjectModel.fromJson(e)).toList();
  }

  ProjectModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    // tasks(count) → [{"count": 5}]
    final tasksList = json['tasks'];
    if (tasksList != null && tasksList is List && tasksList.isNotEmpty) {
      tasksCount = tasksList[0]['count'];
    } else {
      tasksCount = 0;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['user_id'] = userId;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';
  bool get isArchived => status == 'archived';
}
