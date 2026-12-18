import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/document_provider.dart';
import '../models/document_model.dart';

class AddDocumentScreen extends StatefulWidget {
  const AddDocumentScreen({super.key});

  @override
  State<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  final _titleController = TextEditingController();
  final _numberController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _expiryDate;
  String? _selectedCategory;
  int _priority = 0;
  bool _isLoading = false;

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Nouveau document',
        'documentTitle': 'Titre du document',
        'category': 'Catégorie',
        'selectCategory': 'Sélectionner une catégorie',
        'documentNumber': 'Numéro de document',
        'expiryDate': "Date d'expiration",
        'optional': 'Optionnel',
        'notes': 'Notes',
        'priority': 'Priorité',
        'low': 'Basse',
        'medium': 'Moyenne',
        'high': 'Haute',
        'save': 'Enregistrer',
        'cancel': 'Annuler',
        'errorTitle': 'Veuillez entrer un titre',
        'errorCategory': 'Veuillez sélectionner une catégorie',
        'pickDate': 'Choisir une date',
      },
      'en': {
        'title': 'New Document',
        'documentTitle': 'Document title',
        'category': 'Category',
        'selectCategory': 'Select a category',
        'documentNumber': 'Document number',
        'expiryDate': 'Expiry date',
        'optional': 'Optional',
        'notes': 'Notes',
        'priority': 'Priority',
        'low': 'Low',
        'medium': 'Medium',
        'high': 'High',
        'save': 'Save',
        'cancel': 'Cancel',
        'errorTitle': 'Please enter a title',
        'errorCategory': 'Please select a category',
        'pickDate': 'Pick a date',
      },
      'ar': {
        'title': 'مستند جديد',
        'documentTitle': 'عنوان المستند',
        'category': 'الفئة',
        'selectCategory': 'اختر فئة',
        'documentNumber': 'رقم المستند',
        'expiryDate': 'تاريخ الانتهاء',
        'optional': 'اختياري',
        'notes': 'ملاحظات',
        'priority': 'الأولوية',
        'low': 'منخفضة',
        'medium': 'متوسطة',
        'high': 'عالية',
        'save': 'حفظ',
        'cancel': 'إلغاء',
        'errorTitle': 'يرجى إدخال عنوان',
        'errorCategory': 'يرجى اختيار فئة',
        'pickDate': 'اختر تاريخاً',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  Future<void> _pickDate(BuildContext context, String lang) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5BA848),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _saveDocument() async {
    final lang = Provider.of<AppProvider>(context, listen: false).locale.languageCode;

    if (_titleController.text.isEmpty) {
      _showError(_getText('errorTitle', lang));
      return;
    }
    if (_selectedCategory == null) {
      _showError(_getText('errorCategory', lang));
      return;
    }

    setState(() => _isLoading = true);

    final doc = DocumentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      category: _selectedCategory!,
      createdAt: DateTime.now(),
      expiryDate: _expiryDate,
      documentNumber: _numberController.text.isEmpty ? null : _numberController.text,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      priority: _priority,
    );

    final docProvider = Provider.of<DocumentProvider>(context, listen: false);
    await docProvider.addDocument(doc);

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(_getText('title', lang)),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF1E5F74)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: _getText('documentTitle', lang),
                  prefixIcon: const Icon(Icons.title, color: Color(0xFF1E5F74)),
                ),
              ),
              const SizedBox(height: 20),
              // Category dropdown
              Text(
                _getText('category', lang),
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E5F74),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: docProvider.categories.map((cat) {
                  final isSelected = _selectedCategory == cat.name;
                  return ChoiceChip(
                    label: Text(cat.name),
                    selected: isSelected,
                    selectedColor: Color(cat.colorValue).withOpacity(0.2),
                    backgroundColor: Colors.grey.shade100,
                    labelStyle: TextStyle(
                      color: isSelected ? Color(cat.colorValue) : Colors.grey.shade700,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: isSelected ? Color(cat.colorValue) : Colors.transparent,
                    ),
                    onSelected: (selected) {
                      setState(() => _selectedCategory = selected ? cat.name : null);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              // Document number
              TextField(
                controller: _numberController,
                decoration: InputDecoration(
                  labelText: '${_getText('documentNumber', lang)} (${_getText('optional', lang)})',
                  prefixIcon: const Icon(Icons.confirmation_number_outlined, color: Color(0xFF1E5F74)),
                ),
              ),
              const SizedBox(height: 20),
              // Expiry date
              GestureDetector(
                onTap: () => _pickDate(context, lang),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Color(0xFF1E5F74)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_getText('expiryDate', lang)} (${_getText('optional', lang)})',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _expiryDate != null
                                  ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                                  : _getText('pickDate', lang),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _expiryDate != null ? const Color(0xFF1E5F74) : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Priority
              Text(
                _getText('priority', lang),
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E5F74),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildPriorityChip(0, _getText('low', lang), Colors.green),
                  const SizedBox(width: 10),
                  _buildPriorityChip(1, _getText('medium', lang), Colors.orange),
                  const SizedBox(width: 10),
                  _buildPriorityChip(2, _getText('high', lang), Colors.red),
                ],
              ),
              const SizedBox(height: 20),
              // Notes
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: '${_getText('notes', lang)} (${_getText('optional', lang)})',
                  prefixIcon: const Icon(Icons.notes, color: Color(0xFF1E5F74)),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 40),
              // Save button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveDocument,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_getText('save', lang)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip(int value, String label, Color color) {
    final isSelected = _priority == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _numberController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
