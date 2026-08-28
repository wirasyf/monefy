import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/backup_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/wallet_provider.dart';
import 'screens/home_screen.dart';
import 'screens/pin_screen.dart';
import 'theme/neubrutalism_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsProvider = SettingsProvider();
  await settingsProvider.loadSettings();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => BackupProvider()),
        ChangeNotifierProvider.value(value: settingsProvider),
      ],
      child: const ExpenseTrackerApp(),
    ),
  );
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;
    return MaterialApp(
      title: 'Monefy',
      theme: NeuTheme.lightTheme,
      darkTheme: NeuTheme.darkTheme,
      themeMode: themeMode,
      home: const AppLockWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppLockWrapper extends StatefulWidget {
  const AppLockWrapper({super.key});

  @override
  State<AppLockWrapper> createState() => _AppLockWrapperState();
}

class _AppLockWrapperState extends State<AppLockWrapper> {
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _checkLockOnStart();
  }

  void _checkLockOnStart() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.isPinEnabled && settings.pin != null) {
      _isLocked = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLocked) {
      return PinScreen(
        onUnlock: () {
          setState(() {
            _isLocked = false;
          });
        },
      );
    }
    return const HomeScreen();
  }
}
