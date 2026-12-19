# DocuCheck

[![Flutter CI & GitHub Pages](https://github.com/souha987/docucheck/actions/workflows/ci.yml/badge.svg)](https://github.com/souha987/docucheck/actions/workflows/ci.yml)

🌐 **Démo en ligne (GitHub Pages)** : https://souha987.github.io/docucheck/

**Numérisation intelligente de documents par caméra & OCR** — Application Flutter multiplateforme qui permet de scanner un document papier (caméra ou galerie), d'en extraire automatiquement le texte via **OCR** (`Tesseract.js`), de le transformer en un **document écrit éditable** avec pré-remplissage intelligent des métadonnées, et de gérer ses échéances avec alertes, recherche instantanée et support multilingue complet (Français, English, العربية avec mode RTL).

## Démonstration vidéo

https://github.com/user-attachments/assets/df4c8210-29fa-42d9-a2a5-a1cbb24c52ed

*(Vidéo source également disponible dans [`docs/demo.mp4`](docs/demo.mp4).)*

## Fonctionnalités principales

- **Scan Caméra / Galerie & Extraction OCR (Image → Document écrit)**
  - Capture photo via appareil photo ou import depuis la galerie (`image_picker`)
  - Extraction automatique du texte par reconnaissance optique de caractères (**OCR** via `Tesseract.js` en FR / EN / AR)
  - Transformation en **document écrit éditable**, avec pré-remplissage intelligent du titre, numéro de document, date d'expiration et catégorie
  - Vue détaillée avec aperçu de l'image scannée, texte écrit complet, copie en un clic dans le presse-papiers et partage (`share_plus`)
- **Authentification complète & Multi-utilisateurs**
  - Inscription, connexion, déconnexion et réinitialisation de mot de passe
  - Compte de démonstration pré-chargé (`demo@docucheck.fr` / `Demo1234!`) + création de nouveaux comptes
- **Tableau de bord & Statistiques en temps réel**
  - Compteurs dynamiques : total des documents, documents expirant bientôt, nombre de catégories
  - Accès rapide aux catégories et liste des documents récents
  - Recherche instantanée par titre, numéro de document ou notes
- **Catégories personnalisables & Alertes d'expiration**
  - 5 catégories par défaut (`Personnel`, `Scolaire`, `Administratif`, `Factures`, `Médical`) + création avec choix de couleur
  - Badge de notification dynamique et séparation entre documents **Expirés** et **Expire bientôt** (≤ 30 jours)
- **Profil utilisateur & Paramètres multilingues (RTL)**
  - Consultation et modification du profil (nom complet, téléphone)
  - Changement de langue à chaud : **Français**, **English**, **العربية** avec bascule automatique **RTL**

## Stack technique

- **Framework** : Flutter 3.x (Material Design 3)
- **OCR** : `Tesseract.js` (Web) & `OcrService` avec parseur de métadonnées
- **Capture d'image** : `image_picker`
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
