import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Créer un compte',
        'subtitle': 'Rejoignez DocuCheck pour gérer vos documents',
        'fullName': 'Nom complet',
        'email': 'Email',
        'phone': 'Téléphone',
        'password': 'Mot de passe',
        'confirmPassword': 'Confirmer le mot de passe',
        'register': "S'inscrire",
        'haveAccount': 'Déjà un compte ?',
        'login': 'Se connecter',
        'errorEmpty': 'Veuillez remplir tous les champs',
        'errorPassword': 'Les mots de passe ne correspondent pas',
        'errorEmail': 'Cet email est déjà utilisé',
      },
      'en': {
        'title': 'Create Account',
        'subtitle': 'Join DocuCheck to manage your documents',
        'fullName': 'Full Name',
        'email': 'Email',
        'phone': 'Phone',
        'password': 'Password',
        'confirmPassword': 'Confirm Password',
        'register': 'Sign Up',
        'haveAccount': 'Already have an account?',
        'login': 'Sign In',
        'errorEmpty': 'Please fill all fields',
        'errorPassword': 'Passwords do not match',
        'errorEmail': 'This email is already used',
      },
      'ar': {
        'title': 'إنشاء حساب',
        'subtitle': 'انضم إلى DocuCheck لإدارة مستنداتك',
        'fullName': 'الاسم الكامل',
        'email': 'البريد الإلكتروني',
        'phone': 'الهاتف',
        'password': 'كلمة المرور',
        'confirmPassword': 'تأكيد كلمة المرور',
        'register': 'إنشاء حساب',
        'haveAccount': 'لديك حساب بالفعل؟',
        'login': 'تسجيل الدخول',
        'errorEmpty': 'يرجى ملء جميع الحقول',
        'errorPassword': 'كلمات المرور غير متطابقة',
        'errorEmail': 'هذا البريد الإلكتروني مستخدم بالفعل',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  Future<void> _register() async {
    final lang = Provider.of<AppProvider>(context, listen: false).locale.languageCode;

    if (_nameController.text.isEmpty || _emailController.text.isEmpty ||
        _passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      _showError(_getText('errorEmpty', lang));
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError(_getText('errorPassword', lang));
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.register(
      _nameController.text,
      _emailController.text,
      _passwordController.text,
      _phoneController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } else if (mounted) {
      _showError(_getText('errorEmail', lang));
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
                Text(
                  _getText('title', lang),
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E5F74),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getText('subtitle', lang),
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: _getText('fullName', lang),
                    prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF1E5F74)),
                  ),
                ),
                const SizedBox(height: 16),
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
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: _getText('phone', lang),
                    prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF1E5F74)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: _getText('password', lang),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF1E5F74)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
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
                    onPressed: _isLoading ? null : _register,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_getText('register', lang)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_getText('haveAccount', lang), style: const TextStyle(color: Colors.grey)),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        _getText('login', lang),
                        style: const TextStyle(color: Color(0xFF5BA848), fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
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
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
