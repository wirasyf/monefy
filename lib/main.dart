import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/backup_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/wallet_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/goal_provider.dart';
import 'providers/debt_provider.dart';
import 'providers/recurring_provider.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/pin_screen.dart';
import 'theme/neubrutalism_theme.dart';

import 'package:home_widget/home_widget.dart';
import 'screens/add_transaction_screen.dart';
import 'utils/notification_helper.dart';
import 'utils/home_widget_helper.dart';

// Global key for navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Store pending widget action to process after PIN unlock
String? _pendingWidgetType;

void _navigateToAddTransaction(String type) {
  Future.delayed(const Duration(milliseconds: 300), () {
    if (navigatorKey.currentState != null) {
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => AddTransactionScreen(
            defaultType: type,
          ),
        ),
      );
    }
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize home widget and sync latest balance
  try {
    await HomeWidget.setAppGroupId(HomeWidgetHelper.appGroupId);
    await HomeWidgetHelper.syncWidget();
  } catch (e) {
    debugPrint('[Main] HomeWidget init notice: $e');
  }

  final settingsProvider = SettingsProvider();
  await settingsProvider.loadSettings();

  // Initialize notifications safely
  try {
    await NotificationHelper.initialize();
    
    // Schedule reminder if enabled
    if (settingsProvider.isReminderEnabled) {
      final lang = settingsProvider.language;
      final title = 'Monefy';
      final body = lang == 'en' ? 'Have you recorded your expenses today?' : 'Sudahkah Anda mencatat pengeluaran hari ini?';
      final status = await NotificationHelper.scheduleDailyReminder(settingsProvider.reminderTime, title, body);
      debugPrint('[Main] Auto-schedule status: $status');
    }
  } catch (e) {
    debugPrint('Error initializing notifications: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => BackupProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => GoalProvider()),
        ChangeNotifierProvider(create: (_) => DebtProvider()),
        ChangeNotifierProvider(create: (_) => RecurringProvider()),
        ChangeNotifierProvider.value(value: settingsProvider),
      ],
      child: const MonefyApp(),
    ),
  );
}

class MonefyApp extends StatefulWidget {
  const MonefyApp({super.key});

  @override
  State<MonefyApp> createState() => _MonefyAppState();
}

class _MonefyAppState extends State<MonefyApp> {
  @override
  void initState() {
    super.initState();
    _checkForWidgetLaunch();
    HomeWidget.widgetClicked.listen(_launchedFromWidget);
  }

  void _checkForWidgetLaunch() {
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_launchedFromWidget);
  }

  void _launchedFromWidget(Uri? uri) {
    if (uri != null && uri.scheme == 'monefy') {
      if (uri.host == 'add') {
        final type = uri.queryParameters['type'] ?? 'Expense';
        if (AppLockWrapper.isLocked) {
          // PIN is active and app is locked — store pending action for after unlock
          _pendingWidgetType = type;
        } else {
          // App is currently unlocked — navigate directly
          _navigateToAddTransaction(type);
        }
      } else if (uri.host == 'home') {
        // Opened to home screen
        _pendingWidgetType = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;
    return MaterialApp(
      navigatorKey: navigatorKey,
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

  /// Tracks whether the app is currently in locked state
  static bool isLocked = false;

  @override
  State<AppLockWrapper> createState() => _AppLockWrapperState();
}

class _AppLockWrapperState extends State<AppLockWrapper> with WidgetsBindingObserver {
  bool _isLocked = false;
  DateTime? _pausedAt;

  static const int _gracePeriodSeconds = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkLockOnStart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Record when the app was paused — don't lock immediately
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedAt != null) {
        final elapsed = DateTime.now().difference(_pausedAt!);
        if (elapsed.inSeconds >= _gracePeriodSeconds) {
          final settings = Provider.of<SettingsProvider>(context, listen: false);
          if (settings.isPinEnabled && settings.pin != null) {
            setState(() {
              _isLocked = true;
              AppLockWrapper.isLocked = true;
            });
          }
        }
        _pausedAt = null;
      }
    }
  }

  void _checkLockOnStart() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.isPinEnabled && settings.pin != null) {
      _isLocked = true;
      AppLockWrapper.isLocked = true;
    } else {
      _isLocked = false;
      AppLockWrapper.isLocked = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLocked) {
      return PinScreen(
        onUnlock: () {
          setState(() {
            _isLocked = false;
            AppLockWrapper.isLocked = false;
          });
          // After unlocking, check if there is a pending widget action
          if (_pendingWidgetType != null) {
            final type = _pendingWidgetType!;
            _pendingWidgetType = null;
            _navigateToAddTransaction(type);
          }
        },
      );
    }
    return const MainNavigationScreen();
  }
}
