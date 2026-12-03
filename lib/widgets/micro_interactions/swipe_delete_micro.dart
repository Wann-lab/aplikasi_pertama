import 'package:flutter/material.dart';

class SwipeDeleteMicro extends StatefulWidget {
  const SwipeDeleteMicro({super.key});

  @override
  State<SwipeDeleteMicro> createState() => _SwipeDeleteMicroState();
}

class _SwipeDeleteMicroState extends State<SwipeDeleteMicro> {
  bool _deleted = false;
  int _keySeed = 0;

  @override
  Widget build(BuildContext context) {
    if (_deleted) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: const Size(0, 34),
          side: const BorderSide(color: Color(0xFF0F203E)),
        ),
        onPressed: () {
          setState(() {
            _deleted = false;
            _keySeed++;
          });
        },
        icon: const Icon(Icons.refresh_rounded,
            size: 15, color: Color(0xFF0F203E)),
        label: const Text(
          'Reset Item',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F203E),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Dismissible(
        key: ValueKey('swipe_item_$_keySeed'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => setState(() => _deleted = true),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 12),
          color: const Color(0xFFEF4444),
          child: const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 20),
        ),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: const Row(
            children: [
              Icon(Icons.drag_indicator_rounded,
                  size: 16, color: Color(0xFF64748B)),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Geser kiri',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Icon(Icons.arrow_back_ios_new_rounded,
                  size: 12, color: Color(0xFFEF4444)),
            ],
          ),
        ),
      ),
    );
  }
}
