import 'package:flutter/material.dart';
import 'package:grey_food_app/blocs/auth/biometric_service.dart';
import 'package:grey_food_app/utilities/theme.dart';

class BiometricToggleTile extends StatefulWidget {
  const BiometricToggleTile({super.key});

  @override
  State<BiometricToggleTile> createState() => _BiometricToggleTileState();
}

class _BiometricToggleTileState extends State<BiometricToggleTile> {
  final _biometricService = BiometricService();
  bool _enabled = false;
  bool _supported = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final supported = await _biometricService.isDeviceSupported();
    final enabled = await _biometricService.isEnabled();
    if (!mounted) return;
    setState(() {
      _supported = supported;
      _enabled = enabled;
      _loading = false;
    });
  }

  Future<void> _handleToggle(bool value) async {
    if (value) {
      final success = await _biometricService.authenticate();
      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not verify. Please try again')),
          );
        }
        return;
      }
    }
    await _biometricService.setEnabled(value);
    if (mounted) setState(() => _enabled = value);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || !_supported) return const SizedBox.shrink();

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeThumbColor: AppColors.primaryPurple,
      title: Text('Fingerprint / Face ID Login', style: AppTextStyles.menuListItem),
      value: _enabled,
      onChanged: _handleToggle,
    );
  }
}