import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'stats_screen.dart';
import 'budget_screen.dart';
import 'settings_screen.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    HomeScreen(),
    StatsScreen(),
    BudgetScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false).fetchTransactions();
      Provider.of<WalletProvider>(context, listen: false).fetchWallets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);

    final navItems = [
      {'label': 'Home'.tr(context), 'icon': Icons.home_outlined, 'activeIcon': Icons.home_rounded},
      {'label': 'Analytics'.tr(context), 'icon': Icons.bar_chart_outlined, 'activeIcon': Icons.bar_chart_rounded},
      {'label': 'Budgets & Goals'.tr(context), 'icon': Icons.savings_outlined, 'activeIcon': Icons.savings_rounded},
      {'label': 'Settings'.tr(context), 'icon': Icons.settings_outlined, 'activeIcon': Icons.settings_rounded},
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.surface,
          border: Border(
            top: BorderSide(color: theme.border, width: 3),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final isSelected = _currentIndex == index;
              final item = navItems[index];

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (_currentIndex != index) {
                      AppHaptics.selection();
                      setState(() {
                        _currentIndex = index;
                      });
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    decoration: isSelected
                        ? NeuTheme.neuDecoration(
                            context,
                            color: theme.secondary,
                            offset: const Offset(2, 2),
                          )
                        : const BoxDecoration(color: Colors.transparent),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? (item['activeIcon'] as IconData) : (item['icon'] as IconData),
                          size: 22,
                          color: theme.text,
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item['label'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                              color: isSelected ? theme.text : theme.text.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
