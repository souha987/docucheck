import 'package:hive/hive.dart';

part 'document_model.g.dart';

@HiveType(typeId: 0)
class DocumentModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String category;

  @HiveField(3)
  String? imagePath;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime? expiryDate;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  String? documentNumber;

  @HiveField(8)
  bool isExpired;

  @HiveField(9)
  int priority;

  @HiveField(10)
  String? extractedText;

  @HiveField(11)
  String? imageBase64;

  DocumentModel({
    required this.id,
    required this.title,
    required this.category,
    this.imagePath,
    required this.createdAt,
    this.expiryDate,
    this.notes,
    this.documentNumber,
    this.isExpired = false,
    this.priority = 0,
    this.extractedText,
    this.imageBase64,
  });
}
