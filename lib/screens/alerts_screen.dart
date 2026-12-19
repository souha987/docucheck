import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/document_provider.dart';
import '../models/document_model.dart';
import 'document_detail_screen.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Alertes',
        'expiringSoon': 'Expire bientôt',
        'expired': 'Expiré',
        'daysLeft': 'jours restants',
        'dayLeft': 'jour restant',
        'today': "Expire aujourd'hui",
        'noAlerts': 'Aucune alerte',
        'allGood': 'Tous vos documents sont à jour',
      },
      'en': {
        'title': 'Alerts',
        'expiringSoon': 'Expiring soon',
        'expired': 'Expired',
        'daysLeft': 'days left',
        'dayLeft': 'day left',
        'today': 'Expires today',
        'noAlerts': 'No alerts',
        'allGood': 'All your documents are up to date',
      },
      'ar': {
        'title': 'التنبيهات',
        'expiringSoon': 'تنتهي قريباً',
        'expired': 'منتهي',
        'daysLeft': 'أيام متبقية',
        'dayLeft': 'يوم متبقي',
        'today': 'تنتهي اليوم',
        'noAlerts': 'لا توجد تنبيهات',
        'allGood': 'جميع مستنداتك محدثة',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final docProvider = Provider.of<DocumentProvider>(context);
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;

    final expiringDocs = docProvider.getExpiringSoon();
    final expiredDocs = docProvider.documents.where((d) {
      if (d.expiryDate == null) return false;
      return d.expiryDate!.isBefore(DateTime.now());
    }).toList();

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(_getText('title', lang))),
        body: expiringDocs.isEmpty && expiredDocs.isEmpty
            ? _buildEmptyState(context, lang)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (expiredDocs.isNotEmpty) ...[
                    _buildSectionHeader(_getText('expired', lang), Colors.red),
                    const SizedBox(height: 12),
                    ...expiredDocs.map((doc) => _buildAlertCard(context, doc, lang, true)),
                    const SizedBox(height: 24),
                  ],
                  if (expiringDocs.isNotEmpty) ...[
                    _buildSectionHeader(_getText('expiringSoon', lang), const Color(0xFFE67E22)),
                    const SizedBox(height: 12),
                    ...expiringDocs.map((doc) => _buildAlertCard(context, doc, lang, false)),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildAlertCard(BuildContext context, DocumentModel doc, String lang, bool isExpired) {
    final daysLeft = doc.expiryDate!.difference(DateTime.now()).inDays;
    String timeText;
    if (isExpired) {
      timeText = _getText('expired', lang);
    } else if (daysLeft == 0) {
      timeText = _getText('today', lang);
    } else if (daysLeft == 1) {
      timeText = '1 ${_getText('dayLeft', lang)}';
    } else {
      timeText = '$daysLeft ${_getText('daysLeft', lang)}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isExpired ? Colors.red.withValues(alpha: 0.3) : const Color(0xFFE67E22).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: isExpired ? Colors.red.withValues(alpha: 0.1) : const Color(0xFFE67E22).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            isExpired ? Icons.error_outline : Icons.access_time,
            color: isExpired ? Colors.red : const Color(0xFFE67E22),
            size: 28,
          ),
        ),
        title: Text(
          doc.title,
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              doc.category,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isExpired ? Colors.red.withValues(alpha: 0.1) : const Color(0xFFE67E22).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                timeText,
                style: TextStyle(
                  color: isExpired ? Colors.red : const Color(0xFFE67E22),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DocumentDetailScreen(document: doc),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String lang) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF5BA848).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline,
              size: 60,
              color: Color(0xFF5BA848),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _getText('noAlerts', lang),
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E5F74),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getText('allGood', lang),
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
