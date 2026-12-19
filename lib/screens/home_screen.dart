import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/document_provider.dart';
import '../providers/auth_provider.dart';
import '../models/document_model.dart';
import 'document_detail_screen.dart';
import 'add_document_screen.dart';
import 'categories_screen.dart';
import 'alerts_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _searchController = TextEditingController();
  bool _isSearching = false;

  String _getText(String key, String lang) {
    final texts = {
      'fr': {
        'home': 'Accueil',
        'documents': 'Documents',
        'alerts': 'Alertes',
        'profile': 'Profil',
        'search': 'Rechercher...',
        'categories': 'Catégories',
        'recent': 'Documents récents',
        'expiring': 'Expire bientôt',
        'all': 'Tous',
        'noDocuments': 'Aucun document',
        'addFirst': 'Ajoutez votre premier document',
        'settings': 'Paramètres',
        'logout': 'Déconnexion',
        'welcome': 'Bienvenue',
      },
      'en': {
        'home': 'Home',
        'documents': 'Documents',
        'alerts': 'Alerts',
        'profile': 'Profile',
        'search': 'Search...',
        'categories': 'Categories',
        'recent': 'Recent documents',
        'expiring': 'Expiring soon',
        'all': 'All',
        'noDocuments': 'No documents',
        'addFirst': 'Add your first document',
        'settings': 'Settings',
        'logout': 'Logout',
        'welcome': 'Welcome',
      },
      'ar': {
        'home': 'الرئيسية',
        'documents': 'المستندات',
        'alerts': 'التنبيهات',
        'profile': 'الملف الشخصي',
        'search': 'بحث...',
        'categories': 'الفئات',
        'recent': 'المستندات الحديثة',
        'expiring': 'تنتهي قريباً',
        'all': 'الكل',
        'noDocuments': 'لا توجد مستندات',
        'addFirst': 'أضف مستندك الأول',
        'settings': 'الإعدادات',
        'logout': 'تسجيل الخروج',
        'welcome': 'مرحباً',
      },
    };
    return texts[lang]?[key] ?? texts['fr']![key]!;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final docProvider = Provider.of<DocumentProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final lang = appProvider.locale.languageCode;
    final isRTL = appProvider.isRTL;

    final screens = [
      _buildHomeTab(context, appProvider, docProvider, authProvider, lang, isRTL),
      const CategoriesScreen(),
      const AlertsScreen(),
      const ProfileScreen(),
    ];

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: _buildAppBar(context, appProvider, authProvider, lang, isRTL),
        body: screens[_currentIndex],
        floatingActionButton: _currentIndex == 0
            ? FloatingActionButton.extended(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddDocumentScreen()),
                  );
                },
                icon: const Icon(Icons.document_scanner_outlined),
                label: Text(
                  lang == 'fr' ? 'Scanner' : lang == 'en' ? 'Scan' : 'مسح',
                  style: const TextStyle(fontFamily: 'Montserrat', fontWeight: FontWeight.w600),
                ),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFF5BA848).withValues(alpha: 0.2),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined, color: Color(0xFF1E5F74)),
              selectedIcon: const Icon(Icons.home, color: Color(0xFF5BA848)),
              label: _getText('home', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.folder_outlined, color: Color(0xFF1E5F74)),
              selectedIcon: const Icon(Icons.folder, color: Color(0xFF5BA848)),
              label: _getText('categories', lang),
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: docProvider.getExpiringSoon().isNotEmpty,
                label: Text('${docProvider.getExpiringSoon().length}'),
                child: const Icon(Icons.notifications_outlined, color: Color(0xFF1E5F74)),
              ),
              selectedIcon: const Icon(Icons.notifications, color: Color(0xFF5BA848)),
              label: _getText('alerts', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline, color: Color(0xFF1E5F74)),
              selectedIcon: const Icon(Icons.person, color: Color(0xFF5BA848)),
              label: _getText('profile', lang),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget? _buildAppBar(BuildContext context, AppProvider appProvider,
      AuthProvider authProvider, String lang, bool isRTL) {
    if (_currentIndex != 0) return null;

    return AppBar(
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: _getText('search', lang),
                border: InputBorder.none,
                hintStyle: const TextStyle(color: Colors.grey),
              ),
              onChanged: (value) => setState(() {}),
            )
          : Text(_getText('welcome', lang)),
      actions: [
        IconButton(
          icon: Icon(_isSearching ? Icons.close : Icons.search, color: const Color(0xFF1E5F74)),
          onPressed: () {
            setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) _searchController.clear();
            });
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Color(0xFF1E5F74)),
          onSelected: (value) {
            if (value == 'settings') {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            } else if (value == 'logout') {
              authProvider.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  const Icon(Icons.settings, color: Color(0xFF1E5F74)),
                  const SizedBox(width: 12),
                  Text(_getText('settings', lang)),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  const Icon(Icons.logout, color: Colors.red),
                  const SizedBox(width: 12),
                  Text(_getText('logout', lang)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHomeTab(BuildContext context, AppProvider appProvider,
      DocumentProvider docProvider, AuthProvider authProvider, String lang, bool isRTL) {
    final searchQuery = _searchController.text;
    final documents = searchQuery.isEmpty
        ? docProvider.documents
        : docProvider.searchDocuments(searchQuery);
    final expiringDocs = docProvider.getExpiringSoon();

    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      color: const Color(0xFF5BA848),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    Icons.description,
                    '${docProvider.documents.length}',
                    _getText('documents', lang),
                    const Color(0xFF5BA848),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    Icons.warning_amber,
                    '${expiringDocs.length}',
                    _getText('expiring', lang),
                    const Color(0xFFE67E22),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    Icons.folder,
                    '${docProvider.categories.length}',
                    _getText('categories', lang),
                    const Color(0xFF2E9CBC),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Categories quick access
            Text(
              _getText('categories', lang),
              style: const TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E5F74),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: docProvider.categories.length,
                itemBuilder: (context, index) {
                  final cat = docProvider.categories[index];
                  final count = docProvider.getDocumentsByCategory(cat.name).length;
                  return _buildCategoryChip(context, cat, count);
                },
              ),
            ),
            const SizedBox(height: 24),
            // Documents list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getText('recent', lang),
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E5F74),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    _getText('all', lang),
                    style: const TextStyle(color: Color(0xFF5BA848)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (documents.isEmpty)
              _buildEmptyState(context, lang)
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  return _buildDocumentCard(context, documents[index], lang);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.8)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(BuildContext context, dynamic cat, int count) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CategoriesScreen(initialCategory: cat.name),
          ),
        );
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Color(cat.colorValue).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(cat.colorValue).withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getCategoryIcon(cat.name),
              color: Color(cat.colorValue),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              cat.name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(cat.colorValue),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                color: Color(cat.colorValue).withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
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

  Widget _buildDocumentCard(BuildContext context, DocumentModel doc, String lang) {
    final isExpiringSoon = doc.expiryDate != null &&
        doc.expiryDate!.difference(DateTime.now()).inDays <= 30 &&
        doc.expiryDate!.difference(DateTime.now()).inDays >= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: isExpiringSoon
                ? const Color(0xFFE67E22).withValues(alpha: 0.1)
                : const Color(0xFF5BA848).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            doc.imagePath != null ? Icons.image : Icons.description,
            color: isExpiringSoon ? const Color(0xFFE67E22) : const Color(0xFF5BA848),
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
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            if (doc.expiryDate != null)
              Text(
                _formatExpiryDate(doc.expiryDate!, lang),
                style: TextStyle(
                  fontSize: 11,
                  color: isExpiringSoon ? const Color(0xFFE67E22) : Colors.grey.shade500,
                  fontWeight: isExpiringSoon ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
          ],
        ),
        trailing: isExpiringSoon
            ? const Icon(Icons.warning_amber, color: Color(0xFFE67E22), size: 20)
            : const Icon(Icons.chevron_right, color: Colors.grey),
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

  String _formatExpiryDate(DateTime date, String lang) {
    final days = date.difference(DateTime.now()).inDays;
    if (days <= 0) {
      return lang == 'fr' ? 'Expiré' : lang == 'en' ? 'Expired' : 'منتهي';
    }
    if (days <= 30) {
      final msg = lang == 'fr' ? 'Expire dans $days j' : lang == 'en' ? 'Expires in $days d' : 'ينتهي في $days ي';
      return msg;
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildEmptyState(BuildContext context, String lang) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.folder_open,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            _getText('noDocuments', lang),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getText('addFirst', lang),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
