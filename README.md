# DocuCheck

**Gestion intelligente des documents administratifs** — Application Flutter multiplateforme avec stockage local Hive, gestion multi-utilisateurs, alertes d'expiration, recherche instantanée et support multilingue complet (Français, English, العربية avec mode RTL).

## Démonstration vidéo

https://github.com/user-attachments/assets/9a5864c4-101b-4aca-ac1b-70762a80e01a

*(Vidéo source également disponible dans [`docs/demo.mp4`](docs/demo.mp4).)*

## Fonctionnalités principales

- **Authentification complète & Multi-utilisateurs**
  - Inscription, connexion, déconnexion et réinitialisation de mot de passe
  - Compte de démonstration pré-chargé (`demo@docucheck.fr` / `Demo1234!`) + création de nouveaux comptes
- **Tableau de bord & Statistiques en temps réel**
  - Compteurs dynamiques : total des documents, documents expirant bientôt, nombre de catégories
  - Accès rapide aux catégories et liste des documents récents
  - Recherche instantanée par titre, numéro de document ou notes
- **Gestion complète des documents**
  - Ajout de documents avec titre, catégorie, numéro, date d'expiration, priorité (`Basse`, `Moyenne`, `Haute`) et notes
  - Vue détaillée avec statut d'expiration visuel, partage (`share_plus`) et suppression sécurisée
  - 6 documents de démonstration pré-chargés (dont documents expirés et expirant bientôt)
- **Catégories personnalisables**
  - 5 catégories par défaut (`Personnel`, `Scolaire`, `Administratif`, `Factures`, `Médical`)
  - Création de nouvelles catégories avec choix de couleur et filtrage par catégorie
- **Alertes d'expiration**
  - Badge de notification dynamique sur l'onglet Alertes
  - Séparation claire entre documents **Expirés** et **Expire bientôt** (≤ 30 jours)
- **Profil utilisateur & Paramètres**
  - Consultation et modification du profil (nom complet, téléphone)
  - Changement de langue à chaud : **Français**, **English**, **العربية** avec bascule automatique **RTL**

## Stack technique

- **Framework** : Flutter 3.x (Material Design 3)
- **State Management** : Provider
- **Base de données locale** : Hive & Hive Flutter (adaptateurs générés via `build_runner`)
- **Internationalisation** : `flutter_localizations` + support FR / EN / AR (RTL)

## Lancer l'application

### Prérequis
- Flutter SDK (`>=3.0.0 <4.0.0`)

### Installation & Exécution

```bash
git clone https://github.com/souha987/docucheck.git
cd docucheck
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Build Web (Production)

```bash
flutter build web --release
```

## Compte de démonstration

| Champ | Valeur |
| --- | --- |
| Email | `demo@docucheck.fr` |
| Mot de passe | `Demo1234!` |
