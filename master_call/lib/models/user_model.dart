class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? profileImage;
  final bool isOnline;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImage,
    this.isOnline = false,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? profileImage,
    bool? isOnline,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      profileImage: map['profileImage'] as String?,
      isOnline: map['isOnline'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'isOnline': isOnline,
    };
  }
}
