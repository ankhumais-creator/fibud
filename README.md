# 💰 FiBud - Financial Budget Manager

<p align="center">
  <img src="assets/icon/fibud_icon.png" alt="FiBud Logo" width="120" height="120">
</p>

<p align="center">
  <strong>A beautiful and intuitive personal finance management app built with Flutter</strong>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#screenshots">Screenshots</a> •
  <a href="#installation">Installation</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#tech-stack">Tech Stack</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.10+-02569B?style=for-the-badge&logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.10+-0175C2?style=for-the-badge&logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-blue?style=for-the-badge" alt="Platform">
</p>

---

## ✨ Features

### 📊 Financial Tracking
- **Interactive Donut Chart** - Beautiful animated pie chart to visualize expenses by category
- **Income & Expense Tracking** - Easily record and manage all your transactions
- **Real-time Balance** - Always know your current financial status
- **Multi-Account Support** - Manage multiple wallets/accounts (Cash, Bank, E-Wallet, etc.)

### 🎯 Goal Management
- **Financial Goals** - Set and track your savings goals
- **Progress Tracking** - Visual progress bars for each goal
- **Goal Categories** - Organize goals by type (Savings, Investment, etc.)

### 🔍 Smart Features
- **Search Transactions** - Quickly find any transaction
- **Category Management** - Create custom expense/income categories with icons
- **Budget Limits** - Set monthly budget limits per category
- **Recurring Transactions** - Automatic transactions for salary, bills, subscriptions
- **Date Filtering** - View transactions by date range
- **Transaction History** - Complete history with swipe-to-delete

### 📤 Data Management
- **Excel Export** - Export all transactions to Excel/CSV format
- **Google Drive Backup** - Securely backup data to Google Drive
- **Cloud Restore** - Restore data from Google Drive backup
- **Local Storage** - Fast and reliable Hive database

### 🔒 Security & Privacy
- **Google Sign-In** - Secure authentication with Google
- **Encrypted Storage** - Sensitive data is encrypted
- **Offline First** - Works without internet connection

### 🎨 User Experience
- **Dark Mode** - Beautiful dark theme for comfortable viewing
- **Multi-language** - Indonesian & English support (i18n ready)
- **Animations** - Smooth transitions and micro-interactions
- **Responsive UI** - Adapts to different screen sizes

---

## 📸 Screenshots

<p align="center">
  <i>Coming soon - Screenshots will be added here</i>
</p>

---

## 🚀 Installation

### Prerequisites
- Flutter SDK 3.10+
- Dart SDK 3.10+
- Android Studio / VS Code
- Firebase project (for Google Sign-In & Drive backup)

### Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/fibud.git

# Navigate to project directory
cd fibud

# Install dependencies
flutter pub get

# Generate Hive adapters
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Firebase Setup (Optional - for cloud features)

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Enable Google Sign-In authentication
3. Enable Google Drive API in [Google Cloud Console](https://console.cloud.google.com)
4. Download and add configuration files:
   - `google-services.json` for Android
   - `GoogleService-Info.plist` for iOS
5. Run the app

---

## 🏗️ Architecture

The app follows a **clean modular architecture** with clear separation of concerns:

```
lib/
├── core/                    # Core utilities & constants
│   ├── app_colors.dart      # Color palette
│   ├── date_utils.dart      # Date formatting utilities
│   └── formatters.dart      # Currency formatters
│
├── l10n/                    # Localization
│   ├── app_en.arb           # English strings
│   └── app_id.arb           # Indonesian strings
│
├── models/                  # Data models
│   ├── models.dart          # Category, Transaction, Account, Goal
│   └── models.g.dart        # Hive type adapters (generated)
│
├── providers/               # State management (Provider)
│   ├── auth_provider.dart   # Authentication state
│   ├── goal_provider.dart   # Goals management
│   ├── settings_provider.dart   # App settings
│   └── wallet_provider.dart     # Main financial data
│
├── repositories/            # Data layer
│   └── hive_repository.dart # Local database operations
│
├── screens/                 # App screens
│   ├── home_screen.dart     # Main dashboard
│   ├── search_screen.dart   # Transaction search
│   ├── manage_accounts_screen.dart  # Account management
│   └── manage_categories_screen.dart # Category management
│
├── services/                # Business logic
│   ├── drive_backup_service.dart    # Google Drive operations
│   └── excel_service.dart           # Excel export
│
├── widgets/                 # Reusable UI components
│   ├── common/              # Shared widgets
│   ├── dialogs/             # Form dialogs
│   ├── donut_chart.dart     # Pie chart widget
│   ├── goal/                # Goal-related widgets
│   ├── home/                # Home screen widgets
│   └── transaction_list.dart # Transaction list
│
└── main.dart                # App entry point
```

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.10+ |
| **Language** | Dart 3.10+ |
| **State Management** | Provider |
| **Local Database** | Hive |
| **Authentication** | Firebase Auth + Google Sign-In |
| **Cloud Backup** | Google Drive API |
| **Export** | Excel (xlsx) |
| **Security** | flutter_secure_storage |
| **Localization** | Flutter Intl (ARB) |

### Dependencies

```yaml
# Core
provider: ^6.1.5          # State management
hive: ^2.2.3              # Local NoSQL database
hive_flutter: ^1.1.0      # Hive Flutter bindings

# Firebase & Google
firebase_core: ^3.8.1
firebase_auth: ^5.3.4
google_sign_in: ^6.2.2
googleapis: ^14.0.0

# Utilities
excel: ^4.0.6             # Excel export
intl: ^0.20.2             # Internationalization
flutter_secure_storage: ^9.2.4  # Encrypted storage
```

---

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/widget_test.dart
```

---

## 📦 Build

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release
```

### iOS

```bash
# Build for iOS
flutter build ios --release
```

### Web

```bash
# Build for web
flutter build web --release
```

---

## 🌐 Localization

The app supports multiple languages:

| Language | Status |
|----------|--------|
| 🇮🇩 Indonesian (Bahasa) | ✅ Complete |
| 🇺🇸 English | ✅ Complete |

To add a new language:
1. Create `lib/l10n/app_xx.arb` (where `xx` is language code)
2. Run `flutter gen-l10n`
3. Update `supportedLocales` in `main.dart`

---

## 📋 Roadmap

- [x] Income & Expense tracking
- [x] Interactive donut chart
- [x] Multi-account support
- [x] Financial goals
- [x] Google Drive backup
- [x] Excel export
- [x] Dark mode
- [x] Multi-language support
- [x] Recurring transactions
- [x] Budget limits per category
- [ ] Widgets for home screen
- [ ] Biometric authentication
- [ ] Monthly/yearly reports

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Andi**

- GitHub: [@yourusername](https://github.com/yourusername)

---

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev) - UI framework
- [Hive](https://docs.hivedb.dev) - Lightning fast database
- [Provider](https://pub.dev/packages/provider) - State management
- Material Design icons

---

<p align="center">
  Made with ❤️ using Flutter
</p>

<p align="center">
  <a href="#-fibud---financial-budget-manager">⬆ Back to top</a>
</p>
