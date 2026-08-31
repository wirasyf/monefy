import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/backup_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../widgets/neu_switch.dart';
import '../utils/notification_helper.dart';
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
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- ACCOUNT SECTION ---
          const Text(
            'ACCOUNT',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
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
                      ? 'Signed in as'
                      : 'Sign in with Google',
                  subtitle: backupProvider.currentUser?.email ?? 'Connect to Google Drive',
                  trailingWidget: backupProvider.currentUser != null
                      ? GestureDetector(
                          onTap: () async {
                            await backupProvider.signOut();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Signed out')),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: NeuTheme.neuDecoration(context, color: theme.accent, offset: const Offset(2, 2)),
                            child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                        )
                      : GestureDetector(
                          onTap: () async {
                            await backupProvider.signIn();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                            child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- PREFERENCES SECTION ---
          const Text(
            'PREFERENCES',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.category_outlined,
                  title: 'Manage Categories',
                  subtitle: 'Add or remove transaction categories',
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
                  title: 'Manage Wallets',
                  subtitle: 'Add or remove wallets',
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
                  title: 'Dark Mode',
                  subtitle: 'Toggle dark mode appearance',
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.themeMode == ThemeMode.dark,
                    activeColor: theme.primary,
                    onChanged: (val) {
                      settingsProvider.setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- REMINDER SECTION ---
          const Text(
            'REMINDER',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.notifications_outlined,
                  title: 'Daily Reminder',
                  subtitle: settingsProvider.isReminderEnabled
                      ? 'Active at ${_formatTime(settingsProvider.reminderTime)}'
                      : 'Remind to record expenses',
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.isReminderEnabled,
                    activeColor: theme.primary,
                    onChanged: (val) async {
                      if (val) {
                        final permissionGranted = await NotificationHelper.requestPermission();
                        if (!context.mounted) return;
                        if (!permissionGranted) {
                          // Permission denied — revert the toggle
                          _showNotificationDialog(context, 'Alarm permission denied. Please enable "Alarms & reminders" in app settings.', theme, isError: true);
                          return;
                        }
                        await settingsProvider.setReminderEnabled(true);
                        final statusMessage = await NotificationHelper.scheduleDailyReminder(settingsProvider.reminderTime);
                        if (!context.mounted) return;
                        if (!statusMessage.startsWith('Gagal')) {
                          _showNotificationDialog(context, statusMessage, theme);
                        } else {
                          _showNotificationDialog(context, statusMessage, theme, isError: true);
                        }
                      } else {
                        await settingsProvider.setReminderEnabled(false);
                        await NotificationHelper.cancelReminder();
                        if (!context.mounted) return;
                        _showNotificationDialog(context, 'Reminder disabled', theme);
                      }
                    },
                  ),
                ),
                if (settingsProvider.isReminderEnabled) ...[
                  _buildDivider(theme),
                  _buildSettingsTile(
                    theme: theme,
                    icon: Icons.access_time,
                    title: 'Reminder Time',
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
                        await settingsProvider.setReminderTime(picked);
                        final statusMessage = await NotificationHelper.scheduleDailyReminder(picked);
                        if (!context.mounted) return;
                        if (!statusMessage.startsWith('Gagal')) {
                          _showNotificationDialog(context, 'Updated & $statusMessage', theme);
                        } else {
                          _showNotificationDialog(context, statusMessage, theme, isError: true);
                        }
                      }
                    },
                  ),
                ],
                _buildDivider(theme),
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.notifications_active_outlined,
                  title: 'Test Notification',
                  subtitle: 'Tap to trigger a test notification instantly',
                  onTap: () async {
                    await NotificationHelper.testNotification();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- DATA SECTION ---
          const Text(
            'DATA',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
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
                  title: 'Backup to Google Drive',
                  subtitle: 'Upload your data to the cloud',
                  onTap: () async {
                    if (backupProvider.currentUser == null) {
                      _showNotificationDialog(context, 'Please sign in with Google first', theme, isError: true);
                      return;
                    }
                    await backupProvider.backupDatabase();
                    if (!context.mounted) return;
                    _showNotificationDialog(context, 'Backup Completed!', theme);
                  },
                ),
                _buildDivider(theme),
                // Restore from Google Drive
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.cloud_download_outlined,
                  title: 'Restore from Google Drive',
                  subtitle: 'Download backup from the cloud',
                  onTap: () async {
                    if (backupProvider.currentUser == null) {
                      _showNotificationDialog(context, 'Please sign in with Google first', theme, isError: true);
                      return;
                    }
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: theme.border, width: 3),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        title: const Text('Restore data?', style: TextStyle(fontWeight: FontWeight.w900)),
                        content: const Text('This will replace all current data with the backup.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold))),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restore', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red))),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await backupProvider.restoreDatabase();
                      await txProvider.fetchTransactions();
                      if (!context.mounted) return;
                      _showNotificationDialog(context, 'Restore Completed!', theme);
                    }
                  },
                ),
                _buildDivider(theme),
                // Export to Excel
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.table_chart_outlined,
                  title: 'Export to Excel',
                  subtitle: 'Download your data as .xlsx file',
                  onTap: () async {
                    await txProvider.exportToExcel();
                    if (!context.mounted) return;
                    _showNotificationDialog(context, 'Excel Exported!', theme);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- SECURITY SECTION ---
          const Text(
            'SECURITY',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.lock_outline,
                  title: 'App PIN Lock',
                  subtitle: settingsProvider.isPinEnabled ? 'PIN is active' : 'Protect your data with a PIN',
                  trailingWidget: NeuSwitch(
                    value: settingsProvider.isPinEnabled,
                    activeColor: theme.primary,
                    onChanged: (val) {
                      if (val) {
                        // User wants to enable, show dialog to set PIN
                        _showChangePinDialog(context, settingsProvider, theme, isInitialSetup: true);
                      } else {
                        // User wants to disable
                        settingsProvider.setPinEnabled(false);
                        _showNotificationDialog(context, 'PIN Lock disabled', theme);
                      }
                    },
                  ),
                ),
                if (settingsProvider.isPinEnabled) ...[
                  _buildDivider(theme),
                  _buildSettingsTile(
                    theme: theme,
                    icon: Icons.password,
                    title: 'Change PIN',
                    subtitle: 'Update your security PIN',
                    onTap: () {
                      _showChangePinDialog(context, settingsProvider, theme);
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- ABOUT SECTION ---
          const Text(
            'ABOUT',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
          ),
          const SizedBox(height: 10),
          NeuCard(
            color: theme.surface,
            child: Column(
              children: [
                _buildSettingsTile(
                  theme: theme,
                  icon: Icons.info_outline,
                  title: 'App Version',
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
            Text(isError ? 'Error' : 'Success', style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('OK', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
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
        title: Text(isInitialSetup ? 'Create PIN' : 'Change PIN', style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Container(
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.length == 4) {
                await settingsProvider.setPinEnabled(true);
                await settingsProvider.savePin(controller.text);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  _showNotificationDialog(context, isInitialSetup ? 'PIN enabled!' : 'PIN updated!', theme);
                }
              }
            },
            child: Text('Save', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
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
