import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/document_model.dart';
import '../models/category_model.dart';

class DocumentProvider extends ChangeNotifier {
  List<DocumentModel> _documents = [];
  List<CategoryModel> _categories = [];

  List<DocumentModel> get documents => _documents;
  List<CategoryModel> get categories => _categories;

  DocumentProvider() {
    _loadData();
  }

  void _loadData() {
    final docsBox = Hive.box<DocumentModel>('documents');
    final catsBox = Hive.box<CategoryModel>('categories');

    _documents = docsBox.values.toList();
    _categories = catsBox.values.toList();

    // Add default categories if none exist
    if (_categories.isEmpty) {
      _addDefaultCategories();
    }

    // Add demo data if no documents
    if (_documents.isEmpty) {
      _addDemoData();
    }

    notifyListeners();
  }

  void _addDefaultCategories() {
    final defaultCats = [
      CategoryModel(id: '1', name: 'Personnel', colorValue: 0xFF5BA848, createdAt: DateTime.now()),
      CategoryModel(id: '2', name: 'Scolaire', colorValue: 0xFF2E9CBC, createdAt: DateTime.now()),
      CategoryModel(id: '3', name: 'Administratif', colorValue: 0xFF1E5F74, createdAt: DateTime.now()),
      CategoryModel(id: '4', name: 'Factures', colorValue: 0xFFB8E0B8, createdAt: DateTime.now()),
      CategoryModel(id: '5', name: 'Médical', colorValue: 0xFFE8E8E8, createdAt: DateTime.now()),
    ];

    final catsBox = Hive.box<CategoryModel>('categories');
    for (var cat in defaultCats) {
      catsBox.put(cat.id, cat);
    }
    _categories = defaultCats;
  }

  void _addDemoData() {
    final docsBox = Hive.box<DocumentModel>('documents');
    final now = DateTime.now();

    final demoDocs = [
      DocumentModel(
        id: 'demo1',
        title: "Carte d'identité",
        category: 'Personnel',
        createdAt: now,
        expiryDate: now.add(const Duration(days: 180)),
        documentNumber: 'ID-2024-001',
        notes: "Carte nationale d'identité",
        priority: 2,
      ),
      DocumentModel(
        id: 'demo2',
        title: 'Passeport',
        category: 'Personnel',
        createdAt: now,
        expiryDate: now.add(const Duration(days: 365)),
        documentNumber: 'PP-2023-456',
        notes: 'Passeport biométrique',
        priority: 2,
      ),
      DocumentModel(
        id: 'demo3',
        title: 'Diplôme Licence',
        category: 'Scolaire',
        createdAt: now,
        documentNumber: 'DIP-2022-789',
        notes: 'Licence en Informatique',
        priority: 1,
      ),
      DocumentModel(
        id: 'demo4',
        title: 'Contrat de location',
        category: 'Administratif',
        createdAt: now,
        expiryDate: now.add(const Duration(days: 90)),
        documentNumber: 'LOC-2024-012',
        notes: 'Appartement centre-ville',
        priority: 1,
      ),
      DocumentModel(
        id: 'demo5',
        title: 'Facture Électricité',
        category: 'Factures',
        createdAt: now,
        expiryDate: now.add(const Duration(days: 12)),
        documentNumber: 'FAC-2024-345',
        notes: 'Mai 2024 - 85€',
        priority: 1,
      ),
      DocumentModel(
        id: 'demo6',
        title: "Attestation d'assurance",
        category: 'Administratif',
        createdAt: now.subtract(const Duration(days: 370)),
        expiryDate: now.subtract(const Duration(days: 5)),
        documentNumber: 'ASS-2023-998',
        notes: 'Assurance habitation à renouveler',
        isExpired: true,
        priority: 2,
      ),
    ];

    for (var doc in demoDocs) {
      docsBox.put(doc.id, doc);
    }
    _documents = demoDocs;
  }

  Future<void> addDocument(DocumentModel doc) async {
    final box = Hive.box<DocumentModel>('documents');
    await box.put(doc.id, doc);
    _documents.insert(0, doc);
    notifyListeners();
  }

  Future<void> deleteDocument(String id) async {
    final box = Hive.box<DocumentModel>('documents');
    await box.delete(id);
    _documents.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  Future<void> addCategory(CategoryModel cat) async {
    final box = Hive.box<CategoryModel>('categories');
    await box.put(cat.id, cat);
    _categories.add(cat);
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    final box = Hive.box<CategoryModel>('categories');
    await box.delete(id);
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  List<DocumentModel> getDocumentsByCategory(String category) {
    return _documents.where((d) => d.category == category).toList();
  }

  List<DocumentModel> getExpiringSoon() {
    final now = DateTime.now();
    return _documents.where((d) {
      if (d.expiryDate == null) return false;
      final diff = d.expiryDate!.difference(now).inDays;
      return diff >= 0 && diff <= 30;
    }).toList();
  }

  List<DocumentModel> searchDocuments(String query) {
    return _documents.where((d) {
      return d.title.toLowerCase().contains(query.toLowerCase()) ||
             (d.documentNumber?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
             (d.notes?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }
}
