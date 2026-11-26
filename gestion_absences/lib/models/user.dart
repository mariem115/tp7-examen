class User {
  int? id;
  String email;

  User({this.id, required this.email});

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        email: json["email"] ?? "",
      );
}
