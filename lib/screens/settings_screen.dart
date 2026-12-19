import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'language_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Paramètres',
        'language': 'Langue',
        'current': 'Actuelle',
        'about': 'À propos',
        'version': 'Version 1.0.0',
        'appName': 'DocuCheck',
        'description': 'Gestion intelligente des documents administratifs',
      },
      'en': {
        'title': 'Settings',
        'language': 'Language',
        'current': 'Current',
        'about': 'About',
        'version': 'Version 1.0.0',
        'appName': 'DocuCheck',
        'description': 'Smart administrative document management',
      },
      'ar': {
        'title': 'الإعدادات',
        'language': 'اللغة',
        'current': 'الحالية',
        'about': 'حول',
        'version': 'الإصدار 1.0.0',
        'appName': 'DocuCheck',
        'description': 'إدارة ذكية للمستندات الإدارية',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(_getText('title', lang))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Language section
            _buildSectionHeader(_getText('language', lang)),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5BA848).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.language, color: Color(0xFF5BA848)),
                ),
                title: Text(_getText('language', lang)),
                subtitle: Text('${_getText('current', lang)}: ${appProvider.getLanguageName()}'),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LanguageScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // About section
            _buildSectionHeader(_getText('about', lang)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8BB8FF), Color(0xFFB8F0C8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        size: 40,
                        color: Color(0xFF1E5F74),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _getText('appName', lang),
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E5F74),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getText('version', lang),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getText('description', lang),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1E5F74),
      ),
    );
  }
}
