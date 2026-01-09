class User {
  String? userId;
  String? name;
  String? email;
  String? phone;
  String? regDate;
  String? profileImage;

  User(
      {this.userId,
      this.name,
      this.email,
      this.phone,
      this.regDate,
      this.profileImage});

  User.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'].toString();
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    regDate = json['reg_date'];
    profileImage = json['profile_image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['reg_date'] = regDate;
    data['profile_image'] = profileImage;
    return data;
  }
}
