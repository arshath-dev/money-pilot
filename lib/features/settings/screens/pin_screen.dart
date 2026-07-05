import 'package:flutter/material.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';

// Note: In a complete implementation, this would use the crypto package to hash the PIN
// and verify it against AppSettingsTable pinHash and pinSalt.
// For Batch 5 foundation, we just implement the UI and basic callback.

class PinScreen extends StatefulWidget {
  final bool isSettingPin;
  final Function(String pin) onComplete;

  const PinScreen({
    super.key,
    required this.isSettingPin,
    required this.onComplete,
  });

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String? _firstPin; // Used when setting a new PIN to confirm

  void _onDigitPressed(String digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin += digit;
      });

      if (_pin.length == 4) {
        Future.delayed(const Duration(milliseconds: 200), _handleComplete);
      }
    }
  }

  void _onBackspacePressed() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  void _handleComplete() {
    if (widget.isSettingPin) {
      if (_firstPin == null) {
        setState(() {
          _firstPin = _pin;
          _pin = '';
        });
      } else {
        if (_pin == _firstPin) {
          widget.onComplete(_pin);
        } else {
          // Mismatch
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PINs do not match. Try again.'), backgroundColor: Colors.red),
          );
          setState(() {
            _firstPin = null;
            _pin = '';
          });
        }
      }
    } else {
      widget.onComplete(_pin);
      setState(() {
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = widget.isSettingPin 
        ? (_firstPin == null ? 'Set a 4-digit PIN' : 'Confirm your PIN')
        : 'Enter your PIN';

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(Icons.lock_outline, size: 48, color: context.appColors.primary),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                bool isFilled = index < _pin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? context.appColors.primary : Colors.transparent,
                    border: Border.all(
                      color: isFilled ? context.appColors.primary : context.appColors.textSecondary,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),
            const Spacer(),
            _buildNumpad(),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildNumpad() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumpadButton('1'),
              _buildNumpadButton('2'),
              _buildNumpadButton('3'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumpadButton('4'),
              _buildNumpadButton('5'),
              _buildNumpadButton('6'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumpadButton('7'),
              _buildNumpadButton('8'),
              _buildNumpadButton('9'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 72),
              _buildNumpadButton('0'),
              _buildNumpadButton('⌫', isBackspace: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumpadButton(String label, {bool isBackspace = false}) {
    return InkWell(
      onTap: isBackspace ? _onBackspacePressed : () => _onDigitPressed(label),
      customBorder: const CircleBorder(),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontSize: isBackspace ? 24 : 28,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
