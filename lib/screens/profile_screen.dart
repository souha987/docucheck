import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'title': 'Profil',
        'edit': 'Modifier',
        'save': 'Enregistrer',
        'fullName': 'Nom complet',
        'email': 'Email',
        'phone': 'Téléphone',
        'memberSince': 'Membre depuis',
        'logout': 'Déconnexion',
        'logoutConfirm': 'Voulez-vous vraiment vous déconnecter ?',
        'cancel': 'Annuler',
        'documents': 'Documents',
        'categories': 'Catégories',
      },
      'en': {
        'title': 'Profile',
        'edit': 'Edit',
        'save': 'Save',
        'fullName': 'Full Name',
        'email': 'Email',
        'phone': 'Phone',
        'memberSince': 'Member since',
        'logout': 'Logout',
        'logoutConfirm': 'Do you really want to logout?',
        'cancel': 'Cancel',
        'documents': 'Documents',
        'categories': 'Categories',
      },
      'ar': {
        'title': 'الملف الشخصي',
        'edit': 'تعديل',
        'save': 'حفظ',
        'fullName': 'الاسم الكامل',
        'email': 'البريد الإلكتروني',
        'phone': 'الهاتف',
        'memberSince': 'عضو منذ',
        'logout': 'تسجيل الخروج',
        'logoutConfirm': 'هل تريد تسجيل الخروج حقاً؟',
        'cancel': 'إلغاء',
        'documents': 'المستندات',
        'categories': 'الفئات',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;
    final user = authProvider.currentUser;

    if (user != null && !_isEditing) {
      _nameController.text = user.fullName;
      _phoneController.text = user.phone ?? '';
    }

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getText('title', lang)),
          actions: [
            TextButton(
              onPressed: () {
                if (_isEditing) {
                  authProvider.updateProfile(_nameController.text, _phoneController.text);
                }
                setState(() => _isEditing = !_isEditing);
              },
              child: Text(
                _isEditing ? _getText('save', lang) : _getText('edit', lang),
                style: const TextStyle(
                  color: Color(0xFF5BA848),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8BB8FF), Color(0xFFB8F0C8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5BA848).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.person,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // User info cards
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildInfoField(
                        _getText('fullName', lang),
                        user?.fullName ?? '',
                        _nameController,
                        Icons.person_outline,
                        _isEditing,
                      ),
                      const Divider(height: 32),
                      _buildInfoField(
                        _getText('email', lang),
                        user?.email ?? '',
                        null,
                        Icons.email_outlined,
                        false,
                      ),
                      const Divider(height: 32),
                      _buildInfoField(
                        _getText('phone', lang),
                        user?.phone ?? '',
                        _phoneController,
                        Icons.phone_outlined,
                        _isEditing,
                      ),
                      const Divider(height: 32),
                      _buildInfoRow(
                        _getText('memberSince', lang),
                        user != null
                            ? '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'
                            : '',
                        Icons.calendar_today_outlined,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Logout button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showLogoutDialog(context, authProvider, lang),
                  icon: const Icon(Icons.logout),
                  label: Text(_getText('logout', lang)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoField(String label, String value, TextEditingController? controller,
      IconData icon, bool isEditing) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF5BA848).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF5BA848), size: 22),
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
              isEditing && controller != null
                  ? TextField(
                      controller: controller,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                      ),
                    )
                  : Text(
                      value.isEmpty ? '-' : value,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF2E9CBC).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF2E9CBC), size: 22),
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider, String lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_getText('logout', lang)),
        content: Text(_getText('logoutConfirm', lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_getText('cancel', lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              authProvider.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text(_getText('logout', lang)),
          ),
        ],
      ),
    );
  }
}
