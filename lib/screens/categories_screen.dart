import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/document_provider.dart';
import '../models/category_model.dart';
import 'document_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final String? initialCategory;
  const CategoriesScreen({super.key, this.initialCategory});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _selectedCategory;

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Catégories',
        'addCategory': 'Nouvelle catégorie',
        'categoryName': 'Nom de la catégorie',
        'color': 'Couleur',
        'create': 'Créer',
        'cancel': 'Annuler',
        'documents': 'documents',
        'noDocs': 'Aucun document dans cette catégorie',
        'delete': 'Supprimer',
        'deleteConfirm': 'Supprimer cette catégorie ?',
      },
      'en': {
        'title': 'Categories',
        'addCategory': 'New Category',
        'categoryName': 'Category name',
        'color': 'Color',
        'create': 'Create',
        'cancel': 'Cancel',
        'documents': 'documents',
        'noDocs': 'No documents in this category',
        'delete': 'Delete',
        'deleteConfirm': 'Delete this category?',
      },
      'ar': {
        'title': 'الفئات',
        'addCategory': 'فئة جديدة',
        'categoryName': 'اسم الفئة',
        'color': 'اللون',
        'create': 'إنشاء',
        'cancel': 'إلغاء',
        'documents': 'مستندات',
        'noDocs': 'لا توجد مستندات في هذه الفئة',
        'delete': 'حذف',
        'deleteConfirm': 'حذف هذه الفئة؟',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final docProvider = Provider.of<DocumentProvider>(context);
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getText('title', lang)),
          actions: [
            IconButton(
              icon: const Icon(Icons.add, color: Color(0xFF5BA848)),
              onPressed: () => _showAddCategoryDialog(context, lang),
            ),
          ],
        ),
        body: _selectedCategory != null
            ? _buildCategoryDetail(context, docProvider, lang, isRTL)
            : _buildCategoriesList(context, docProvider, lang, isRTL),
      ),
    );
  }

  Widget _buildCategoriesList(BuildContext context, DocumentProvider docProvider, String lang, bool isRTL) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docProvider.categories.length,
      itemBuilder: (context, index) {
        final cat = docProvider.categories[index];
        final count = docProvider.getDocumentsByCategory(cat.name).length;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Color(cat.colorValue).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _getCategoryIcon(cat.name),
                color: Color(cat.colorValue),
                size: 28,
              ),
            ),
            title: Text(
              cat.name,
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              '$count ${_getText('documents', lang)}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Color(cat.colorValue),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
            onTap: () {
              setState(() => _selectedCategory = cat.name);
            },
            onLongPress: () => _showDeleteCategoryDialog(context, cat, lang),
          ),
        );
      },
    );
  }

  Widget _buildCategoryDetail(BuildContext context, DocumentProvider docProvider, String lang, bool isRTL) {
    final docs = docProvider.getDocumentsByCategory(_selectedCategory!);
    return Column(
      children: [
        AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1E5F74)),
            onPressed: () => setState(() => _selectedCategory = null),
          ),
          title: Text(_selectedCategory!),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        Expanded(
          child: docs.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 60, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text(
                        _getText('noDocs', lang),
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5BA848).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.description, color: Color(0xFF5BA848)),
                        ),
                        title: Text(doc.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: doc.expiryDate != null
                            ? Text('${doc.expiryDate!.day}/${doc.expiryDate!.month}/${doc.expiryDate!.year}')
                            : null,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DocumentDetailScreen(document: doc),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddCategoryDialog(BuildContext context, String lang) {
    final nameController = TextEditingController();
    Color selectedColor = const Color(0xFF5BA848);
    final colors = [
      const Color(0xFF5BA848),
      const Color(0xFF1E5F74),
      const Color(0xFF2E9CBC),
      const Color(0xFFE67E22),
      const Color(0xFFE74C3C),
      const Color(0xFF9B59B6),
      const Color(0xFF34495E),
      const Color(0xFF1ABC9C),
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_getText('addCategory', lang)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: _getText('categoryName', lang),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _getText('color', lang),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            StatefulBuilder(
              builder: (context, setDialogState) {
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: colors.map((color) {
                    final isSelected = color == selectedColor;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_getText('cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final docProvider = Provider.of<DocumentProvider>(context, listen: false);
                docProvider.addCategory(CategoryModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  colorValue: selectedColor.toARGB32(),
                  createdAt: DateTime.now(),
                ));
                Navigator.of(context).pop();
              }
            },
            child: Text(_getText('create', lang)),
          ),
        ],
      ),
    );
  }

  void _showDeleteCategoryDialog(BuildContext context, CategoryModel cat, String lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_getText('delete', lang)),
        content: Text(_getText('deleteConfirm', lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_getText('cancel', lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              final docProvider = Provider.of<DocumentProvider>(context, listen: false);
              docProvider.deleteCategory(cat.id);
              Navigator.of(context).pop();
            },
            child: Text(_getText('delete', lang)),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'personnel': return Icons.person;
      case 'scolaire': return Icons.school;
      case 'administratif': return Icons.business;
      case 'factures': return Icons.receipt;
      case 'médical': return Icons.local_hospital;
      default: return Icons.folder;
    }
  }
}
