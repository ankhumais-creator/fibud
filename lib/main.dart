import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/utils/currency_formatter.dart';
import 'core/utils/error_handler.dart';
import 'screens/home_screen.dart';
import 'providers/wallet_provider.dart';
import 'models/models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize error handler
  ErrorHandler.init();
  
  // Run app in guarded zone
  ErrorHandler.runGuarded(() async {
    // Initialize intl for Indonesian locale
    await initializeDateFormatting('id_ID', null);
    
    // Initialize Hive
    await Hive.initFlutter();
    
    // Register Hive Adapters
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(TransactionItemAdapter());
    Hive.registerAdapter(RecurringFrequencyAdapter());
    Hive.registerAdapter(RecurringTransactionAdapter());
    
    runApp(const FiBudApp());
  });
}

class FiBudApp extends StatefulWidget {
  const FiBudApp({super.key});

  @override
  State<FiBudApp> createState() => _FiBudAppState();
}

class _FiBudAppState extends State<FiBudApp> {
  final WalletProvider _walletProvider = WalletProvider();
  bool _isLoading = true;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await _walletProvider.init();
      // Sync CurrencyFormatter with saved currency
      CurrencyFormatter.setCurrency(
        _walletProvider.currencyCode,
        _walletProvider.currencySymbol,
      );
      _walletProvider.addListener(() {
        // Update CurrencyFormatter when provider changes
        CurrencyFormatter.setCurrency(
          _walletProvider.currencyCode,
          _walletProvider.currencySymbol,
        );
        setState(() {});
      });
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _initError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: _walletProvider.isDark ? Brightness.light : Brightness.dark,
    ));

    if (_isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFF8F9FD),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Color(0xFF6C5CE7)),
                const SizedBox(height: 20),
                Text(
                  'Memuat data...',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Show error screen if initialization failed
    if (_initError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFF8F9FD),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Color(0xFFFF7675)),
                  const SizedBox(height: 20),
                  const Text(
                    'Gagal Buka Aplikasi',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _initError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _initError = null;
                      });
                      _initializeApp();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C5CE7),
                    ),
                    child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FiBud',
      // Pemilih tanggal dan teks bawaan Flutter ikut berbahasa Indonesia.
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      
      // --- LIGHT THEME ---
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F9FD),
        primaryColor: const Color(0xFF2D3436),
        cardColor: Colors.white,
        dividerColor: Colors.grey[200],
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2D3436),
          secondary: Color(0xFF6C5CE7),
          surface: Colors.white,
          onSurface: Color(0xFF2D3436),
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
        bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent),
      ),

      // --- DARK THEME ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.white,
        cardColor: const Color(0xFF1E1E1E),
        dividerColor: const Color(0xFF2C2C2C),
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          secondary: Color(0xFF6C5CE7),
          surface: Color(0xFF1E1E1E),
          onSurface: Colors.white,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
        bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent),
      ),
      
      themeMode: _walletProvider.isDark ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(provider: _walletProvider),
    );
  }
}