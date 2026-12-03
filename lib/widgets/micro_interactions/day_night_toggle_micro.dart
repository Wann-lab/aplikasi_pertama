import 'package:flutter/material.dart';

class DayNightToggleMicro extends StatefulWidget {
  const DayNightToggleMicro({super.key});

  @override
  State<DayNightToggleMicro> createState() => _DayNightToggleMicroState();
}

class _DayNightToggleMicroState extends State<DayNightToggleMicro> {
  bool _isNight = true;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _isNight = !_isNight),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeInOutCubic,
        width: 82,
        height: 42,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: _isNight ? const Color(0xFF0F172A) : const Color(0xFF38BDF8),
          border: Border.all(
            color:
                _isNight ? const Color(0xFF334155) : const Color(0xFF0284C7),
            width: 1.2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 10,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 240),
                opacity: _isNight ? 1.0 : 0.0,
                child: const Icon(Icons.auto_awesome,
                    size: 12, color: Color(0xFFFDE047)),
              ),
            ),
            AnimatedAlign(
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutBack,
              alignment:
                  _isNight ? Alignment.centerRight : Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 340),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isNight
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFFACC15),
                ),
                child: Icon(
                  _isNight ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  size: 18,
                  color: _isNight
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFB45309),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
