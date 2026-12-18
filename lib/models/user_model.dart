import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 2)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String password;

  @HiveField(3)
  String fullName;

  @HiveField(4)
  String? phone;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  String? avatarPath;

  UserModel({
    required this.id,
    required this.email,
    required this.password,
    required this.fullName,
    this.phone,
    required this.createdAt,
    this.avatarPath,
  });
}
