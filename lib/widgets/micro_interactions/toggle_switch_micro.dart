import 'package:flutter/material.dart';

class ToggleSwitchMicro extends StatefulWidget {
  final ValueChanged<bool>? onChanged;
  const ToggleSwitchMicro({super.key, this.onChanged});

  @override
  State<ToggleSwitchMicro> createState() => _ToggleSwitchMicroState();
}

class _ToggleSwitchMicroState extends State<ToggleSwitchMicro> {
  bool _isOn = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _isOn = !_isOn);
        widget.onChanged?.call(_isOn);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: 72,
        height: 40,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: _isOn ? const Color(0xFF3B5BFD) : const Color(0xFFE2E8F0),
          boxShadow: [
            BoxShadow(
              color: (_isOn ? const Color(0xFF3B5BFD) : Colors.black)
                  .withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment: _isOn ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
