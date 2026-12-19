import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final isRTL = appProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8BB8FF), Color(0xFFB8F0C8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.language,
                      size: 50,
                      color: Color(0xFF1E5F74),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    _getTitle(appProvider.locale.languageCode),
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E5F74),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    _getSubtitle(appProvider.locale.languageCode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                _buildLanguageCard(
                  context,
                  'Français',
                  'FR',
                  '🇫🇷',
                  appProvider.locale.languageCode == 'fr',
                  () => appProvider.setLanguage('fr'),
                ),
                const SizedBox(height: 16),
                _buildLanguageCard(
                  context,
                  'English',
                  'EN',
                  '🇬🇧',
                  appProvider.locale.languageCode == 'en',
                  () => appProvider.setLanguage('en'),
                ),
                const SizedBox(height: 16),
                _buildLanguageCard(
                  context,
                  'العربية',
                  'AR',
                  '🇸🇦',
                  appProvider.locale.languageCode == 'ar',
                  () => appProvider.setLanguage('ar'),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      appProvider.setFirstLaunchDone();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text(
                      _getContinueText(appProvider.locale.languageCode),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getTitle(String lang) {
    switch (lang) {
      case 'en': return 'Choose Language';
      case 'ar': return 'اختر اللغة';
      default: return 'Choisir la langue';
    }
  }

  String _getSubtitle(String lang) {
    switch (lang) {
      case 'en': return 'Select your preferred language for the app';
      case 'ar': return 'اختر لغتك المفضلة للتطبيق';
      default: return "Sélectionnez votre langue préférée pour l'application";
    }
  }

  String _getContinueText(String lang) {
    switch (lang) {
      case 'en': return 'Continue';
      case 'ar': return 'متابعة';
      default: return 'Continuer';
    }
  }

  Widget _buildLanguageCard(
    BuildContext context,
    String name,
    String code,
    String flag,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5BA848).withValues(alpha: 0.1) : Colors.grey.shade50,
          border: Border.all(
            color: isSelected ? const Color(0xFF5BA848) : Colors.grey.shade200,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF5BA848) : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF5BA848),
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}
