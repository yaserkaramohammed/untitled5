class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.photoUrl,
  });

  Map<String, dynamic> toMap() => {
    "uid": uid,
    "name": name,
    "email": email,
    "phone": phone,
    "photoUrl": photoUrl,
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    uid: map["uid"] ?? "",
    name: map["name"] ?? "",
    email: map["email"] ?? "",
    phone: map["phone"] ?? "",
    photoUrl: map["photoUrl"] ?? "",
  );
}
