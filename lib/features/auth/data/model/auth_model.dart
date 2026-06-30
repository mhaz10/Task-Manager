class AuthModel {
  String? accessToken;
  String? refreshToken;
  String? tokenType;
  int? expiresIn;
  AuthUserModel? user;

  AuthModel({
    this.accessToken,
    this.refreshToken,
    this.tokenType,
    this.expiresIn,
    this.user,
  });

  AuthModel.fromJson(Map<String, dynamic> json) {
    accessToken = json['access_token'];
    refreshToken = json['refresh_token'];
    tokenType = json['token_type'];
    expiresIn = json['expires_in'];
    final userJson = json['user'] ?? json;
    user = AuthUserModel.fromJson(userJson);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['access_token'] = accessToken;
    data['refresh_token'] = refreshToken;
    data['token_type'] = tokenType;
    data['expires_in'] = expiresIn;
    if (user != null) data['user'] = user!.toJson();
    return data;
  }
}

class AuthUserModel {
  String? id;
  String? email;
  String? name;
  String? avatarUrl;
  bool? emailVerified;
  String? createdAt;

  AuthUserModel({
    this.id,
    this.email,
    this.name,
    this.avatarUrl,
    this.emailVerified,
    this.createdAt,
  });

  AuthUserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    name = json['user_metadata']?['name'];
    avatarUrl = json['user_metadata']?['avatar_url'];
    emailVerified = json['user_metadata']?['email_verified'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['email'] = email;
    data['user_metadata'] = {
      'name': name,
      'avatar_url': avatarUrl,
      'email_verified': emailVerified,
    };
    data['created_at'] = createdAt;
    return data;
  }
}
