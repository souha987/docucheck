import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? iconName;

  @HiveField(3)
  int colorValue;

  @HiveField(4)
  DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.iconName,
    required this.colorValue,
    required this.createdAt,
  });
}
