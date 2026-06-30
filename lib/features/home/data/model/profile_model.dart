// GET  /rest/v1/profiles?id=eq.USER_ID&select=*
// PATCH /rest/v1/profiles?id=eq.USER_ID

class ProfileModel {
  String? id;
  String? name;
  String? email;
  String? avatarUrl;
  String? createdAt;
  String? updatedAt;

  ProfileModel({
    this.id,
    this.name,
    this.email,
    this.avatarUrl,
    this.createdAt,
    this.updatedAt,
  });

  // Supabase returns a List → take first element
  factory ProfileModel.fromList(List<dynamic> list) {
    return ProfileModel.fromJson(list.first);
  }

  ProfileModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    avatarUrl = json['avatar_url'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['avatar_url'] = avatarUrl;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
