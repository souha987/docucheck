import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/app_provider.dart';
import '../providers/document_provider.dart';
import '../models/document_model.dart';

class DocumentDetailScreen extends StatelessWidget {
  final DocumentModel document;
  const DocumentDetailScreen({super.key, required this.document});

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'details': 'Détails',
        'category': 'Catégorie',
        'number': 'Numéro',
        'created': 'Créé le',
        'expiry': 'Expire le',
        'notes': 'Notes',
        'priority': 'Priorité',
        'share': 'Partager',
        'delete': 'Supprimer',
        'deleteConfirm': 'Supprimer ce document ?',
        'cancel': 'Annuler',
        'notSpecified': 'Non spécifié',
        'low': 'Basse',
        'medium': 'Moyenne',
        'high': 'Haute',
        'writtenDoc': 'Document écrit (Texte extrait OCR)',
        'scannedImage': 'Image scannée',
        'copyText': 'Copier le texte',
        'copied': 'Texte copié dans le presse-papiers',
      },
      'en': {
        'details': 'Details',
        'category': 'Category',
        'number': 'Number',
        'created': 'Created on',
        'expiry': 'Expires on',
        'notes': 'Notes',
        'priority': 'Priority',
        'share': 'Share',
        'delete': 'Delete',
        'deleteConfirm': 'Delete this document?',
        'cancel': 'Cancel',
        'notSpecified': 'Not specified',
        'low': 'Low',
        'medium': 'Medium',
        'high': 'High',
        'writtenDoc': 'Written document (OCR text)',
        'scannedImage': 'Scanned image',
        'copyText': 'Copy text',
        'copied': 'Text copied to clipboard',
      },
      'ar': {
        'details': 'التفاصيل',
        'category': 'الفئة',
        'number': 'الرقم',
        'created': 'تم الإنشاء في',
        'expiry': 'ينتهي في',
        'notes': 'ملاحظات',
        'priority': 'الأولوية',
        'share': 'مشاركة',
        'delete': 'حذف',
        'deleteConfirm': 'حذف هذا المستند؟',
        'cancel': 'إلغاء',
        'notSpecified': 'غير محدد',
        'low': 'منخفضة',
        'medium': 'متوسطة',
        'high': 'عالية',
        'writtenDoc': 'المستند المكتوب (النص المستخرج)',
        'scannedImage': 'الصورة الممسوحة',
        'copyText': 'نسخ النص',
        'copied': 'تم نسخ النص إلى الحافظة',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  String _getPriorityText(int priority, String lang) {
    switch (priority) {
      case 0: return _getText('low', lang);
      case 1: return _getText('medium', lang);
      case 2: return _getText('high', lang);
      default: return _getText('low', lang);
    }
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 0: return Colors.green;
      case 1: return Colors.orange;
      case 2: return Colors.red;
      default: return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final docProvider = Provider.of<DocumentProvider>(context);
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;

    final isExpired = document.expiryDate != null &&
        document.expiryDate!.isBefore(DateTime.now());
    final isExpiringSoon = document.expiryDate != null &&
        !isExpired &&
        document.expiryDate!.difference(DateTime.now()).inDays <= 30;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          slivers: [
            // App Bar with image or gradient
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isExpired
                          ? [Colors.red.shade300, Colors.red.shade500]
                          : isExpiringSoon
                              ? [const Color(0xFFF0C27B), const Color(0xFFE67E22)]
                              : [const Color(0xFF8BB8FF), const Color(0xFFB8F0C8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.description,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        if (isExpired || isExpiringSoon)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isExpired
                                  ? (lang == 'fr' ? 'Expiré' : lang == 'en' ? 'Expired' : 'منتهي')
                                  : '${document.expiryDate!.difference(DateTime.now()).inDays} ${lang == 'fr' ? 'jours restants' : lang == 'en' ? 'days left' : 'أيام متبقية'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: () {
                    final body = document.extractedText != null && document.extractedText!.isNotEmpty
                        ? '${document.title}\n${document.category}\n${document.documentNumber ?? ''}\n\n${document.extractedText}'
                        : '${document.title}\n${document.category}\n${document.documentNumber ?? ''}';
                    Share.share(
                      body,
                      subject: document.title,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  onPressed: () => _showDeleteDialog(context, docProvider, lang),
                ),
              ],
            ),
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      document.title,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E5F74),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Info cards
                    _buildInfoCard(
                      _getText('category', lang),
                      document.category,
                      Icons.folder_outlined,
                      const Color(0xFF5BA848),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      _getText('number', lang),
                      document.documentNumber ?? _getText('notSpecified', lang),
                      Icons.confirmation_number_outlined,
                      const Color(0xFF2E9CBC),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      _getText('created', lang),
                      '${document.createdAt.day}/${document.createdAt.month}/${document.createdAt.year}',
                      Icons.calendar_today_outlined,
                      const Color(0xFF1E5F74),
                    ),
                    const SizedBox(height: 12),
                    if (document.expiryDate != null)
                      _buildInfoCard(
                        _getText('expiry', lang),
                        '${document.expiryDate!.day}/${document.expiryDate!.month}/${document.expiryDate!.year}',
                        Icons.access_time,
                        isExpired ? Colors.red : const Color(0xFFE67E22),
                      ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      _getText('priority', lang),
                      _getPriorityText(document.priority, lang),
                      Icons.flag_outlined,
                      _getPriorityColor(document.priority),
                    ),
                    const SizedBox(height: 24),
                    // Scanned image
                    if (document.imageBase64 != null && document.imageBase64!.isNotEmpty) ...[
                      Text(
                        _getText('scannedImage', lang),
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E5F74),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.memory(
                          base64Decode(document.imageBase64!),
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    // Written document (OCR extracted text)
                    if (document.extractedText != null && document.extractedText!.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _getText('writtenDoc', lang),
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E5F74),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: document.extractedText!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_getText('copied', lang)),
                                  backgroundColor: const Color(0xFF5BA848),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy, size: 18, color: Color(0xFF5BA848)),
                            label: Text(
                              _getText('copyText', lang),
                              style: const TextStyle(color: Color(0xFF5BA848), fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5BA848).withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF5BA848).withValues(alpha: 0.25)),
                        ),
                        child: SelectableText(
                          document.extractedText!,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            height: 1.55,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    // Notes
                    if (document.notes != null && document.notes!.isNotEmpty) ...[
                      Text(
                        _getText('notes', lang),
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E5F74),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          document.notes!,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, DocumentProvider docProvider, String lang) {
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
              docProvider.deleteDocument(document.id);
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text(_getText('delete', lang)),
          ),
        ],
      ),
    );
  }
}
