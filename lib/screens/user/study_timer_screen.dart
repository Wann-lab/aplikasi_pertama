import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_theme.dart';

class StudyTimerScreen extends StatefulWidget {
  const StudyTimerScreen({super.key});

  @override
  State<StudyTimerScreen> createState() => _StudyTimerScreenState();
}

class _StudyTimerScreenState extends State<StudyTimerScreen> {
  static const List<int> _presetMinutes = [15, 25, 45, 60];
  int _selectedMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isBreakMode = false;
  int _completedSessions = 0;
  Timer? _timer;

  void _selectPreset(int minutes) {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreakMode = false;
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        HapticFeedback.mediumImpact();
        setState(() {
          _isRunning = false;
          if (!_isBreakMode) {
            _completedSessions++;
            _isBreakMode = true;
            _remainingSeconds = 5 * 60;
          } else {
            _isBreakMode = false;
            _remainingSeconds = _selectedMinutes * 60;
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isBreakMode
                    ? 'Sesi fokus selesai! Waktunya istirahat 5 menit.'
                    : 'Istirahat selesai! Siap lanjut sesi fokus berikutnya.',
              ),
            ),
          );
        }
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreakMode = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  String _formatTime(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalTarget =
        _isBreakMode ? 5 * 60 : (_selectedMinutes * 60).clamp(1, 36000);
    final progress = (_remainingSeconds / totalTarget).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: Text(
          'Timer Belajar & Fokus',
          style: AppTheme.jakarta(fontWeight: FontWeight.w800),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F203E), Color(0xFF172C52)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.champagneGold.withValues(alpha: 0.45),
                  width: 1.4,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: _isBreakMode
                          ? AppColors.emeraldPass.withValues(alpha: 0.2)
                          : AppColors.champagneGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isBreakMode
                          ? 'MODE ISTIRAHAT (5 MENIT)'
                          : 'POMODORO DEEP WORK • $_selectedMinutes MENIT',
                      style: AppTheme.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _isBreakMode
                            ? AppColors.emeraldPass
                            : AppColors.champagneGold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 210,
                    height: 210,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 210,
                          height: 210,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.12),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _isBreakMode
                                  ? AppColors.emeraldPass
                                  : AppColors.champagneGold,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTime(_remainingSeconds),
                              style: AppTheme.mono(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isRunning ? 'Sedang berjalan...' : 'Siap fokus',
                              style: AppTheme.jakarta(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.champagneGold,
                            foregroundColor: const Color(0xFF0A1428),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _toggleTimer,
                          icon: Icon(
                            _isRunning
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            _isRunning ? 'Jeda' : 'Mulai Fokus',
                            style: AppTheme.jakarta(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white30),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _resetTimer,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(
                            'Reset',
                            style: AppTheme.jakarta(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Durasi Sesi Fokus',
              style: AppTheme.jakarta(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F203E),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _presetMinutes.map((mins) {
                final active = !_isBreakMode && _selectedMinutes == mins;
                return ChoiceChip(
                  label: Text('$mins Menit'),
                  selected: active,
                  selectedColor: AppColors.champagneGold,
                  labelStyle: AppTheme.jakarta(
                    fontWeight: FontWeight.w700,
                    color: active
                        ? const Color(0xFF0A1428)
                        : (isDark ? Colors.white : const Color(0xFF0F203E)),
                  ),
                  onSelected: (_) => _selectPreset(mins),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF131B2E) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1428),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.champagneGold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sesi Fokus Selesai Hari Ini',
                          style: AppTheme.jakarta(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color:
                                isDark ? Colors.white : const Color(0xFF0F203E),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Gunakan teknik Pomodoro 25 menit fokus + 5 menit istirahat sebelum kuis.',
                          style: AppTheme.jakarta(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white60
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$_completedSessions',
                    style: AppTheme.mono(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.emeraldPass,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
