import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/backup_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../widgets/neu_switch.dart';
import '../utils/notification_helper.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';
import '../utils/home_widget_helper.dart';
import 'category_management_screen.dart';
import 'wallet_management_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final backupProvider = Provider.of<BackupProvider>(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'.tr(context)),
        automaticallyImplyLeading: Navigator.canPop(context),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 84),
        children: [
          // --- ACCOUNT SECTION ---
          Text(
            'ACCOUNT'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                // Google Sign In
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.account_circle_outlined,
                  title: backupProvider.currentUser != null
                      ? 'Signed in as'.tr(context)
                      : 'Sign in with Google'.tr(context),
                  subtitle: backupProvider.currentUser?.email ?? 'Connect to Google Drive'.tr(context),
                  trailingWidget: backupProvider.currentUser != null
                      ? GestureDetector(
                          onTap: () async {
                            await backupProvider.signOut();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Signed out'.tr(context))),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: NeuTheme.neuDecoration(context, color: theme.accent, offset: const Offset(2, 2)),
                            child: Text('Sign Out'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                        )
                      : GestureDetector(
                          onTap: () async {
                            await backupProvider.signIn();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                            child: Text('Sign In'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- PREFERENCES SECTION ---
          Text(
            'PREFERENCES'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.language,
                  title: 'Language'.tr(context),
                  subtitle: 'Change app language'.tr(context),
                  trailingWidget: DropdownButton<String>(
                    value: settingsProvider.language,
                    items: const [
                      DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        settingsProvider.setLanguage(val);
                        _showNotificationDialog(context, val == 'en' ? 'Language changed to English' : 'Bahasa diubah ke Bahasa Indonesia', theme);
                      }
                    },
                    underline: const SizedBox(),
                  ),
                ),
                _buildDivider(theme),
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.category_outlined,
                  title: 'Manage Categories'.tr(context),
                  subtitle: 'Add or remove transaction categories'.tr(context),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CategoryManagementScreen()),
                    );
                  },
                ),
                _buildDivider(theme),
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Manage Wallets'.tr(context),
                  subtitle: 'Add or remove wallets'.tr(context),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const WalletManagementScreen()),
                    );
                  },
                ),
                _buildDivider(theme),
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode'.tr(context),
                  subtitle: 'Toggle dark mode appearance'.tr(context),
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.themeMode == ThemeMode.dark,
                    activeColor: theme.primary,
                    onChanged: (val) {
                      AppHaptics.selection();
                      settingsProvider.setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
                    },
                  ),
                ),
                _buildDivider(theme),
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.vibration,
                  title: 'Haptic Feedback'.tr(context),
                  subtitle: 'Tactile vibration response on touches'.tr(context),
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.isHapticEnabled,
                    activeColor: theme.primary,
                    onChanged: (val) {
                      settingsProvider.setHapticEnabled(val);
                      AppHaptics.selection();
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- REMINDER SECTION ---
          Text(
            'REMINDER'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.notifications_outlined,
                  title: 'Daily Reminder'.tr(context),
                  subtitle: settingsProvider.isReminderEnabled
                      ? '${'Active at'.tr(context)} ${_formatTime(settingsProvider.reminderTime)}'
                      : 'Remind to record expenses'.tr(context),
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.isReminderEnabled,
                    activeColor: theme.primary,
                    onChanged: (val) async {
                      if (val) {
                        final permissionGranted = await NotificationHelper.requestPermission();
                        if (!context.mounted) return;
                        if (!permissionGranted) {
                          // Notification permission denied — revert the toggle
                          _showNotificationDialog(context, 'Notification permission denied. Please enable notifications in app settings.'.tr(context), theme, isError: true);
                          return;
                        }
                        final bodyText = 'Have you recorded your expenses today?'.tr(context);
                        await settingsProvider.setReminderEnabled(true);
                        final statusMessage = await NotificationHelper.scheduleDailyReminder(
                          settingsProvider.reminderTime,
                          'Monefy',
                          bodyText,
                        );
                        if (!context.mounted) return;
                        if (!statusMessage.startsWith('Failed') && !statusMessage.startsWith('Gagal')) {
                          _showNotificationDialog(context, '${'Reminder activated at'.tr(context)} ${_formatTime(settingsProvider.reminderTime)}', theme);
                        } else {
                          _showNotificationDialog(context, statusMessage, theme, isError: true);
                        }
                      } else {
                        await settingsProvider.setReminderEnabled(false);
                        await NotificationHelper.cancelReminder();
                        if (!context.mounted) return;
                        _showNotificationDialog(context, 'Reminder disabled'.tr(context), theme);
                      }
                    },
                  ),
                ),
                if (settingsProvider.isReminderEnabled) ...[
                  _buildDivider(theme),
                  _buildSettingsTile(
                    theme: theme,
                    icon: Icons.access_time,
                    title: 'Reminder Time'.tr(context),
                    subtitle: _formatTime(settingsProvider.reminderTime),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: settingsProvider.reminderTime,
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(
                                primary: theme.text,
                                onPrimary: theme.primary,
                                onSurface: theme.text,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        if (!context.mounted) return;
                        final bodyText = 'Have you recorded your expenses today?'.tr(context);
                        await settingsProvider.setReminderTime(picked);
                        final statusMessage = await NotificationHelper.scheduleDailyReminder(
                          picked,
                          'Monefy',
                          bodyText,
                        );
                        if (!context.mounted) return;
                        if (!statusMessage.startsWith('Failed') && !statusMessage.startsWith('Gagal')) {
                          _showNotificationDialog(context, '${'Reminder updated to'.tr(context)} ${_formatTime(picked)}', theme);
                        } else {
                          _showNotificationDialog(context, statusMessage, theme, isError: true);
                        }
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- HOME SCREEN WIDGET SECTION ---
          Text(
            'HOME SCREEN WIDGET'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.widgets_outlined,
                  title: 'Sync Balance to Widget'.tr(context),
                  subtitle: 'Update live balance on Android home screen'.tr(context),
                  onTap: () async {
                    AppHaptics.light();
                    await HomeWidgetHelper.syncWidget();
                    if (!context.mounted) return;
                    _showNotificationDialog(context, 'Widget balance updated!'.tr(context), theme);
                  },
                ),
                _buildDivider(theme),
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.info_outline,
                  title: 'How to Add Widget'.tr(context),
                  subtitle: 'How to place Monefy on your home screen'.tr(context),
                  onTap: () {
                    AppHaptics.light();
                    _showHowToAddWidgetDialog(context, theme);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- DATA SECTION ---
          Text(
            'DATA'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                // Backup to Google Drive
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.cloud_upload_outlined,
                  title: 'Backup to Google Drive'.tr(context),
                  subtitle: 'Upload your data to the cloud'.tr(context),
                  onTap: () async {
                    if (backupProvider.currentUser == null) {
                      _showNotificationDialog(context, 'Please sign in with Google first'.tr(context), theme, isError: true);
                      return;
                    }
                    await backupProvider.backupDatabase();
                    if (!context.mounted) return;
                    _showNotificationDialog(context, 'Backup Completed!'.tr(context), theme);
                  },
                ),
                _buildDivider(theme),
                // Restore from Google Drive
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.cloud_download_outlined,
                  title: 'Restore from Google Drive'.tr(context),
                  subtitle: 'Download backup from the cloud'.tr(context),
                  onTap: () async {
                    if (backupProvider.currentUser == null) {
                      _showNotificationDialog(context, 'Please sign in with Google first'.tr(context), theme, isError: true);
                      return;
                    }
                    
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (ctx) => const Center(child: CircularProgressIndicator()),
                    );

                    final backups = await backupProvider.getAvailableBackups();
                    
                    if (!context.mounted) return;
                    Navigator.pop(context); // Close loading dialog

                    if (backups.isEmpty) {
                      _showNotificationDialog(context, 'No backups found on Google Drive'.tr(context), theme, isError: true);
                      return;
                    }

                    final selectedFileId = await showDialog<String>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: theme.border, width: 3),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        title: Text('Select Backup'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
                        content: SizedBox(
                          width: double.maxFinite,
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: backups.length,
                            separatorBuilder: (context, index) => Divider(color: theme.border.withValues(alpha: 0.1)),
                            itemBuilder: (context, index) {
                              final file = backups[index];
                              final dateStr = file.createdTime != null 
                                  ? file.createdTime!.toLocal().toString().split('.')[0] 
                                  : 'Unknown date'.tr(context);
                              return ListTile(
                                title: Text(file.name ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                subtitle: Text(dateStr, style: const TextStyle(fontSize: 12)),
                                onTap: () => Navigator.pop(ctx, file.id),
                              );
                            },
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, null),
                            child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );

                    if (selectedFileId == null) return;
                    if (!context.mounted) return;

                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: theme.border, width: 3),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        title: Text('Restore data?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
                        content: Text('This will replace all current data with the backup.'.tr(context)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold))),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Restore'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red))),
                        ],
                      ),
                    );
                    
                    if (confirm == true) {
                      if (!context.mounted) return;
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => const Center(child: CircularProgressIndicator()),
                      );
                      
                      try {
                        await backupProvider.restoreDatabase(selectedFileId);
                        await txProvider.fetchTransactions();
                        await walletProvider.fetchWallets();
                        
                        if (!context.mounted) return;
                        Navigator.pop(context); // Close loading dialog
                        _showNotificationDialog(context, 'Restore Completed!'.tr(context), theme);
                      } catch (e) {
                        if (!context.mounted) return;
                        Navigator.pop(context); // Close loading dialog
                        _showNotificationDialog(context, 'Restore Failed'.tr(context), theme, isError: true);
                      }
                    }
                  },
                ),
                _buildDivider(theme),
                // Export to Excel
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.table_chart_outlined,
                  title: 'Export to Excel'.tr(context),
                  subtitle: 'Download your data as .xlsx file'.tr(context),
                  onTap: () async {
                    final error = await txProvider.exportToExcel(wallets: walletProvider.wallets);
                    if (!context.mounted) return;
                    if (error != null) {
                      _showNotificationDialog(context, error.tr(context), theme, isError: true);
                    } else {
                      _showNotificationDialog(context, 'Excel Exported!'.tr(context), theme);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- SECURITY SECTION ---
          Text(
            'SECURITY'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.lock_outline,
                  title: 'App PIN Lock'.tr(context),
                  subtitle: settingsProvider.isPinEnabled ? 'PIN is active'.tr(context) : 'Protect your data with a PIN'.tr(context),
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.isPinEnabled,
                    activeColor: theme.primary,
                    onChanged: (val) {
                      if (val) {
                        _showChangePinDialog(context, settingsProvider, theme, isInitialSetup: true);
                      } else {
                        // Ask for current PIN before disabling
                        _showVerifyPinDialog(context, settingsProvider, theme, onVerified: () async {
                          await settingsProvider.setPinEnabled(false);
                          if (context.mounted) {
                            _showNotificationDialog(context, 'PIN Lock disabled'.tr(context), theme);
                          }
                        });
                      }
                    },
                  ),
                ),
                if (settingsProvider.isPinEnabled) ...[
                  if (settingsProvider.canCheckBiometrics) ...[
                    _buildDivider(theme),
                    _buildSettingsTile(
                      theme: theme,
                      icon: Icons.fingerprint,
                      title: 'Biometric Unlock'.tr(context),
                      subtitle: settingsProvider.isBiometricEnabled
                          ? 'Unlock with Fingerprint or Face'.tr(context)
                          : 'Enable biometric authentication'.tr(context),
                      trailingWidget: NeuSwitch(
                        value: settingsProvider.isBiometricEnabled,
                        activeColor: theme.primary,
                        onChanged: (val) async {
                          AppHaptics.selection();
                          if (val) {
                            final success = await settingsProvider.authenticateBiometric(
                              reason: 'Confirm biometric authentication to enable'.tr(context),
                            );
                            if (success) {
                              await settingsProvider.setBiometricEnabled(true);
                              if (context.mounted) {
                                _showNotificationDialog(context, 'Biometric unlock enabled!'.tr(context), theme);
                              }
                            }
                          } else {
                            await settingsProvider.setBiometricEnabled(false);
                            if (context.mounted) {
                              _showNotificationDialog(context, 'Biometric unlock disabled'.tr(context), theme);
                            }
                          }
                        },
                      ),
                    ),
                  ],
                  _buildDivider(theme),
                  _buildSettingsTile(
                    theme: theme,
                    icon: Icons.password,
                    title: 'Change PIN'.tr(context),
                    subtitle: 'Update your security PIN'.tr(context),
                    onTap: () {
                      _showVerifyPinDialog(context, settingsProvider, theme, onVerified: () {
                        _showChangePinDialog(context, settingsProvider, theme, isInitialSetup: false);
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- ABOUT SECTION ---
          Text(
            'ABOUT'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.info_outline,
                  title: 'App Version'.tr(context),
                  subtitle: 'v0.1.0',
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showHowToAddWidgetDialog(BuildContext context, NeuThemeExtension theme) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        backgroundColor: theme.surface,
        title: Row(
          children: [
            Icon(Icons.widgets_outlined, color: theme.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              'How to Add Widget'.tr(context),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: Text(
          '1. Go to your phone\'s Home Screen.\n2. Tap and hold an empty space.\n3. Tap Widgets.\n4. Find Monefy and drag the widget to your screen.'.tr(context),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('OK'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
        ],
      ),
    );
  }

  void _showNotificationDialog(BuildContext context, String message, NeuThemeExtension theme, {bool isError = false}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle, color: isError ? theme.accent : theme.primary, size: 28),
            const SizedBox(width: 10),
            Text(isError ? 'Error'.tr(context) : 'Success'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('OK'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required NeuThemeExtension theme,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailingWidget,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: NeuTheme.neuDecoration(context, 
                color: theme.background,
                offset: const Offset(2, 2),
              ),
              child: Icon(icon, color: theme.text, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: theme.text.withValues(alpha: 0.5), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            trailingWidget ??
                (onTap != null
                    ? Icon(Icons.chevron_right, color: theme.text, size: 22)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(NeuThemeExtension theme) {
    return Container(
      height: 2,
      color: theme.border.withValues(alpha: 0.1),
    );
  }

  void _showVerifyPinDialog(BuildContext context, SettingsProvider settingsProvider, NeuThemeExtension theme, {required VoidCallback onVerified}) {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.border, width: 3),
            borderRadius: BorderRadius.circular(0),
          ),
          title: Text('Verify PIN'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Enter current PIN'.tr(context), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: 8),
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    hintText: '••••',
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              if (errorText != null) ...[
                const SizedBox(height: 8),
                Text(errorText!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
            ),
            TextButton(
              onPressed: () {
                if (controller.text == settingsProvider.pin) {
                  Navigator.pop(ctx);
                  onVerified();
                } else {
                  setDialogState(() {
                    errorText = 'Incorrect PIN'.tr(context);
                    controller.clear();
                  });
                }
              },
              child: Text('OK'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.primary)),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePinDialog(BuildContext context, SettingsProvider settingsProvider, NeuThemeExtension theme, {bool isInitialSetup = false}) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: !isInitialSetup,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text(isInitialSetup ? 'Create PIN'.tr(context) : 'Change PIN'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(isInitialSetup ? 'Enter new PIN'.tr(context) : 'Enter new PIN'.tr(context), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(
              decoration: NeuTheme.neuDecoration(context, color: theme.surface),
              child: TextField(
                controller: controller,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: 8),
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: '••••',
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.length == 4) {
                await settingsProvider.setPinEnabled(true);
                await settingsProvider.savePin(controller.text);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  _showNotificationDialog(context, isInitialSetup ? 'PIN enabled!'.tr(context) : 'PIN updated!'.tr(context), theme);
                }
              }
            },
            child: Text('Save'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
