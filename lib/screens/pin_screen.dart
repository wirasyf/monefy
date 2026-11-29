import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';

class PinScreen extends StatefulWidget {
  final VoidCallback onUnlock;
  
  const PinScreen({super.key, required this.onUnlock});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _enteredPin = '';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryBiometricUnlock();
    });
  }

  Future<void> _tryBiometricUnlock() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.isPinEnabled && settings.isBiometricEnabled && settings.canCheckBiometrics) {
      final success = await settings.authenticateBiometric(
        reason: 'Scan fingerprint or face to unlock Monefy'.tr(context),
      );
      if (success && mounted) {
        AppHaptics.success();
        widget.onUnlock();
      }
    }
  }

  void _onKeyPress(String key) {
    AppHaptics.medium();
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += key;
        _hasError = false;
      });

      if (_enteredPin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onDelete() {
    AppHaptics.light();
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _hasError = false;
      });
    }
  }

  void _verifyPin() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.pin == _enteredPin) {
      AppHaptics.success();
      widget.onUnlock();
    } else {
      AppHaptics.error();
      setState(() {
        _hasError = true;
        _enteredPin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final settings = Provider.of<SettingsProvider>(context);
    final showBiometricButton = settings.isBiometricEnabled && settings.canCheckBiometrics;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: theme.text),
            const SizedBox(height: 24),
            Text(
              'ENTER PIN'.tr(context),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 4),
            ),
            const SizedBox(height: 32),
            
            // PIN Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: index < _enteredPin.length ? theme.text : Colors.transparent,
                    border: Border.all(color: theme.text, width: 3),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
            
            if (_hasError) ...[
              const SizedBox(height: 16),
              Text(
                'INCORRECT PIN'.tr(context),
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2),
              ),
            ] else ...[
              const SizedBox(height: 34),
            ],
            
            const SizedBox(height: 48),
            
            // Keypad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 24,
                crossAxisSpacing: 24,
                childAspectRatio: 1.2,
                children: [
                  for (var i = 1; i <= 9; i++) _buildKey(i.toString(), theme),
                  showBiometricButton ? _buildBiometricKey(theme) : const SizedBox(),
                  _buildKey('0', theme),
                  _buildDeleteKey(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKey(String label, NeuThemeExtension theme) {
    return GestureDetector(
      onTap: () => _onKeyPress(label),
      child: Container(
        decoration: NeuTheme.neuDecoration(context, color: theme.surface),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }

  Widget _buildBiometricKey(NeuThemeExtension theme) {
    return GestureDetector(
      onTap: _tryBiometricUnlock,
      child: Container(
        decoration: NeuTheme.neuDecoration(context, color: theme.primary),
        child: Center(
          child: Icon(Icons.fingerprint, size: 30, color: theme.text),
        ),
      ),
    );
  }

  Widget _buildDeleteKey(NeuThemeExtension theme) {
    return GestureDetector(
      onTap: _onDelete,
      child: Container(
        decoration: NeuTheme.neuDecoration(context, color: theme.accent),
        child: const Center(
          child: Icon(Icons.backspace_outlined, size: 28),
        ),
      ),
    );
  }
}
