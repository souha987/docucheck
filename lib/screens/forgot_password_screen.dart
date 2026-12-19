import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  final bool _obscurePassword = true;

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Mot de passe oublié',
        'subtitle': 'Réinitialisez votre mot de passe',
        'email': 'Email',
        'newPassword': 'Nouveau mot de passe',
        'confirmPassword': 'Confirmer le mot de passe',
        'reset': 'Réinitialiser',
        'success': 'Mot de passe réinitialisé avec succès',
        'error': 'Email non trouvé',
        'errorEmpty': 'Veuillez remplir tous les champs',
        'errorPassword': 'Les mots de passe ne correspondent pas',
        'backToLogin': 'Retour à la connexion',
      },
      'en': {
        'title': 'Forgot Password',
        'subtitle': 'Reset your password',
        'email': 'Email',
        'newPassword': 'New Password',
        'confirmPassword': 'Confirm Password',
        'reset': 'Reset Password',
        'success': 'Password reset successfully',
        'error': 'Email not found',
        'errorEmpty': 'Please fill all fields',
        'errorPassword': 'Passwords do not match',
        'backToLogin': 'Back to Login',
      },
      'ar': {
        'title': 'نسيت كلمة المرور',
        'subtitle': 'أعد تعيين كلمة المرور الخاصة بك',
        'email': 'البريد الإلكتروني',
        'newPassword': 'كلمة المرور الجديدة',
        'confirmPassword': 'تأكيد كلمة المرور',
        'reset': 'إعادة تعيين',
        'success': 'تم إعادة تعيين كلمة المرور بنجاح',
        'error': 'البريد الإلكتروني غير موجود',
        'errorEmpty': 'يرجى ملء جميع الحقول',
        'errorPassword': 'كلمات المرور غير متطابقة',
        'backToLogin': 'العودة إلى تسجيل الدخول',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  Future<void> _resetPassword() async {
    final lang = Provider.of<AppProvider>(context, listen: false).locale.languageCode;

    if (_emailController.text.isEmpty || _newPasswordController.text.isEmpty) {
      _showError(_getText('errorEmpty', lang));
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showError(_getText('errorPassword', lang));
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.resetPassword(
      _emailController.text,
      _newPasswordController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getText('success', lang)),
          backgroundColor: const Color(0xFF5BA848),
        ),
      );
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context).pop();
      });
    } else if (mounted) {
      _showError(_getText('error', lang));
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
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1E5F74)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5BA848).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.lock_reset,
                      size: 40,
                      color: Color(0xFF5BA848),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Center(
                  child: Text(
                    _getText('title', lang),
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E5F74),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    _getText('subtitle', lang),
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: _getText('email', lang),
                    prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF1E5F74)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _newPasswordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: _getText('newPassword', lang),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF1E5F74)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: _getText('confirmPassword', lang),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF1E5F74)),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _resetPassword,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_getText('reset', lang)),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      _getText('backToLogin', lang),
                      style: const TextStyle(
                        color: Color(0xFF2E9CBC),
                        fontWeight: FontWeight.w600,
                      ),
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

  @override
  void dispose() {
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
