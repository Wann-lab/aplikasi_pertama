import 'dart:async';
import 'package:flutter/material.dart';

class SendButtonMicro extends StatefulWidget {
  const SendButtonMicro({super.key});

  @override
  State<SendButtonMicro> createState() => _SendButtonMicroState();
}

class _SendButtonMicroState extends State<SendButtonMicro> {
  int _stage = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _triggerSend() {
    if (_stage == 1) return;
    if (_stage == 2) {
      setState(() => _stage = 0);
      return;
    }
    setState(() => _stage = 1);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      setState(() => _stage = 2);
      _timer = Timer(const Duration(milliseconds: 1800), () {
        if (!mounted) return;
        setState(() => _stage = 0);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = _stage == 2 ? const Color(0xFF10B981) : const Color(0xFF0F203E);
    return GestureDetector(
      onTap: _triggerSend,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          transitionBuilder: (child, anim) => ScaleTransition(
            scale: anim,
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: _stage == 0
              ? const Row(
                  key: ValueKey('idle'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.send_rounded, color: Colors.white, size: 15),
                    SizedBox(width: 6),
                    Text('Send',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13)),
                  ],
                )
              : _stage == 1
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Color(0xFFD4AF37),
                      ),
                    )
                  : const Row(
                      key: ValueKey('sent'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded,
                            color: Colors.white, size: 17),
                        SizedBox(width: 5),
                        Text('Sent',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13)),
                      ],
                    ),
        ),
      ),
    );
  }
}
