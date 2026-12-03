import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Halaman Showcase lengkap berisi 42 komponen Micro-Interaction
/// Kompatibel 100% dengan Flutter SDK bawaan (tanpa package eksternal).
class MicroInteractionsShowcasePage extends StatelessWidget {
  const MicroInteractionsShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <Map<String, dynamic>>[
      {'num': '01', 'title': 'Toggle', 'widget': const Mi01Toggle()},
      {'num': '02', 'title': 'Like Burst', 'widget': const Mi02LikeBurst()},
      {'num': '03', 'title': 'Spinner', 'widget': const Mi03Spinner()},
      {'num': '04', 'title': 'Progress Bar', 'widget': const Mi04ProgressBar()},
      {'num': '05', 'title': 'Checkbox', 'widget': const Mi05Checkbox()},
      {'num': '06', 'title': 'Radio Group', 'widget': const Mi06RadioGroup()},
      {'num': '07', 'title': 'Download', 'widget': const Mi07Download()},
      {'num': '08', 'title': 'Upload', 'widget': const Mi08Upload()},
      {'num': '09', 'title': 'Open Folder', 'widget': const Mi09OpenFolder()},
      {'num': '10', 'title': 'Doc Preview', 'widget': const Mi10DocPreview()},
      {'num': '11', 'title': 'Dot Loader', 'widget': const Mi11DotLoader()},
      {'num': '12', 'title': 'Skeleton', 'widget': const Mi12Skeleton()},
      {'num': '13', 'title': 'Send Button', 'widget': const Mi13SendButton()},
      {'num': '14', 'title': 'Menu → Close', 'widget': const Mi14MenuClose()},
      {'num': '15', 'title': 'Search Expand', 'widget': const Mi15SearchExpand()},
      {'num': '16', 'title': 'Notification', 'widget': const Mi16Notification()},
      {'num': '17', 'title': 'Star Rating', 'widget': const Mi17StarRating()},
      {'num': '18', 'title': 'Range Slider', 'widget': const Mi18RangeSlider()},
      {'num': '19', 'title': 'Tab Switch', 'widget': const Mi19TabSwitch()},
      {'num': '20', 'title': 'Grid ↔ List', 'widget': const Mi20GridList()},
      {'num': '21', 'title': 'Ripple Tap', 'widget': const Mi21RippleTap()},
      {'num': '22', 'title': 'Accordion', 'widget': const Mi22Accordion()},
      {'num': '23', 'title': 'Modal Pop', 'widget': const Mi23ModalPop()},
      {'num': '24', 'title': 'Toast', 'widget': const Mi24Toast()},
      {'num': '25', 'title': 'Avatar Stack', 'widget': const Mi25AvatarStack()},
      {'num': '26', 'title': 'Charging', 'widget': const Mi26Charging()},
      {'num': '27', 'title': 'Equalizer', 'widget': const Mi27Equalizer()},
      {'num': '28', 'title': 'Play / Pause', 'widget': const Mi28PlayPause()},
      {'num': '29', 'title': 'Stepper', 'widget': const Mi29Stepper()},
      {'num': '30', 'title': 'Progress Ring', 'widget': const Mi30ProgressRing()},
      {'num': '31', 'title': 'Card Flip', 'widget': const Mi31CardFlip()},
      {'num': '32', 'title': 'Drag to Sort', 'widget': const Mi32DragToSort()},
      {'num': '33', 'title': 'Swipe Delete', 'widget': const Mi33SwipeDelete()},
      {'num': '34', 'title': 'Typing...', 'widget': const Mi34Typing()},
      {'num': '35', 'title': 'Float Label', 'widget': const Mi35FloatLabel()},
      {'num': '36', 'title': 'Carousel', 'widget': const Mi36Carousel()},
      {'num': '37', 'title': 'Connected', 'widget': const Mi37Connected()},
      {'num': '38', 'title': 'Unlock', 'widget': const Mi38Unlock()},
      {'num': '39', 'title': 'Trash', 'widget': const Mi39Trash()},
      {'num': '40', 'title': 'Copy', 'widget': const Mi40Copy()},
      {'num': '41', 'title': 'Day / Night', 'widget': const Mi41DayNight()},
      {'num': '42', 'title': 'Bar Chart', 'widget': const Mi42BarChart()},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          '42 UI Micro-Interactions',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2937),
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2;
          if (constraints.maxWidth > 950) {
            crossAxisCount = 6;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
          }
          return GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.90,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              return MicroCardShell(
                number: items[i]['num'],
                label: items[i]['title'],
                child: items[i]['widget'],
              );
            },
          );
        },
      ),
    );
  }
}

/// Kartu putih rounded bersih sesuai desain referensi
class MicroCardShell extends StatelessWidget {
  final String number;
  final String label;
  final Widget child;

  const MicroCardShell({
    super.key,
    required this.number,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9CA3AF),
            ),
          ),
          Expanded(child: Center(child: child)),
          Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 01. Toggle
class Mi01Toggle extends StatefulWidget {
  final ValueChanged<bool>? onChanged;
  const Mi01Toggle({super.key, this.onChanged});
  @override
  State<Mi01Toggle> createState() => _Mi01ToggleState();
}
class _Mi01ToggleState extends State<Mi01Toggle> {
  bool on = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => on = !on);
        widget.onChanged?.call(on);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        width: 58,
        height: 32,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: on ? const Color(0xFF4F46E5) : const Color(0xFFD1D5DB),
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutBack,
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

// 02. Like Burst
class Mi02LikeBurst extends StatefulWidget {
  const Mi02LikeBurst({super.key});
  @override
  State<Mi02LikeBurst> createState() => _Mi02LikeBurstState();
}
class _Mi02LikeBurstState extends State<Mi02LikeBurst> {
  bool liked = true;
  double scale = 1.0;

  void _tap() async {
    setState(() {
      liked = !liked;
      scale = 1.38;
    });
    await Future.delayed(const Duration(milliseconds: 140));
    if (mounted) setState(() => scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _tap,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 200),
        curve: Curves.elasticOut,
        child: Icon(
          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: liked ? const Color(0xFFF43F5E) : const Color(0xFF9CA3AF),
          size: 38,
        ),
      ),
    );
  }
}

// 03. Spinner
class Mi03Spinner extends StatefulWidget {
  const Mi03Spinner({super.key});
  @override
  State<Mi03Spinner> createState() => _Mi03SpinnerState();
}
class _Mi03SpinnerState extends State<Mi03Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))
        ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _c,
      child: const SizedBox(
        width: 32,
        height: 32,
        child: CircularProgressIndicator(
          strokeWidth: 3.5,
          valueColor: AlwaysStoppedAnimation(Color(0xFFF97316)),
          backgroundColor: Color(0xFFFFEDD5),
        ),
      ),
    );
  }
}

// 04. Progress Bar
class Mi04ProgressBar extends StatefulWidget {
  final double? value;
  const Mi04ProgressBar({super.key, this.value});
  @override
  State<Mi04ProgressBar> createState() => _Mi04ProgressBarState();
}
class _Mi04ProgressBarState extends State<Mi04ProgressBar> {
  double _localProgress = 1.0;
  @override
  Widget build(BuildContext context) {
    final progress = (widget.value ?? _localProgress).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: () => setState(
          () => _localProgress = _localProgress >= 1.0 ? 0.35 : 1.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 96,
              height: 8,
              color: const Color(0xFFE5E7EB),
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                width: 96 * progress,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Uploading  ',
                  style: TextStyle(fontSize: 8.5, color: Color(0xFF9CA3AF))),
              Text('${(progress * 100).round()}%',
                  style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827))),
            ],
          ),
        ],
      ),
    );
  }
}

// 05. Checkbox
class Mi05Checkbox extends StatefulWidget {
  final ValueChanged<bool>? onChanged;
  const Mi05Checkbox({super.key, this.onChanged});
  @override
  State<Mi05Checkbox> createState() => _Mi05CheckboxState();
}
class _Mi05CheckboxState extends State<Mi05Checkbox> {
  bool checked = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => checked = !checked);
        widget.onChanged?.call(checked);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: checked ? const Color(0xFF10B981) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: checked ? const Color(0xFF10B981) : const Color(0xFF9CA3AF),
            width: 2,
          ),
        ),
        child: checked
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
            : null,
      ),
    );
  }
}

// 06. Radio Group
class Mi06RadioGroup extends StatefulWidget {
  const Mi06RadioGroup({super.key});
  @override
  State<Mi06RadioGroup> createState() => _Mi06RadioGroupState();
}
class _Mi06RadioGroupState extends State<Mi06RadioGroup> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final active = selected == i;
        return GestureDetector(
          onTap: () => setState(() => selected = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFD1D5DB),
                      width: active ? 4 : 1.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 48,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFFC7D2FE)
                        : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// 07. Download
class Mi07Download extends StatefulWidget {
  const Mi07Download({super.key});
  @override
  State<Mi07Download> createState() => _Mi07DownloadState();
}
class _Mi07DownloadState extends State<Mi07Download> {
  bool done = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => done = !done),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: done ? const Color(0xFF10B981) : const Color(0xFF2563EB),
            width: 2.2,
          ),
          color: done ? const Color(0xFFECFDF5) : Colors.white,
        ),
        child: Icon(
          done ? Icons.check_rounded : Icons.arrow_downward_rounded,
          color: done ? const Color(0xFF10B981) : const Color(0xFF2563EB),
          size: 22,
        ),
      ),
    );
  }
}

// 08. Upload
class Mi08Upload extends StatefulWidget {
  const Mi08Upload({super.key});
  @override
  State<Mi08Upload> createState() => _Mi08UploadState();
}
class _Mi08UploadState extends State<Mi08Upload> {
  bool lifting = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => lifting = !lifting),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: AnimatedSlide(
              offset: lifting ? const Offset(0, -0.15) : Offset.zero,
              duration: const Duration(milliseconds: 250),
              child: const Icon(Icons.arrow_upward_rounded,
                  color: Color(0xFF8B5CF6), size: 22),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6),
              borderRadius: BorderRadius.circular(4),
            ),
          )
        ],
      ),
    );
  }
}

// 09. Open Folder
class Mi09OpenFolder extends StatefulWidget {
  const Mi09OpenFolder({super.key});
  @override
  State<Mi09OpenFolder> createState() => _Mi09OpenFolderState();
}
class _Mi09OpenFolderState extends State<Mi09OpenFolder> {
  bool open = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => open = !open),
      child: SizedBox(
        width: 64,
        height: 56,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 58,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFD97706),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              bottom: open ? 14 : 4,
              child: Container(
                width: 44,
                height: 36,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 3, width: 24, color: const Color(0xFF60A5FA)),
                    const SizedBox(height: 3),
                    Container(height: 2.5, width: 30, color: const Color(0xFFD1D5DB)),
                    const SizedBox(height: 2.5),
                    Container(height: 2.5, width: 20, color: const Color(0xFFD1D5DB)),
                  ],
                ),
              ),
            ),
            Container(
              width: 60,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFFBBF24),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 10. Doc Preview
class Mi10DocPreview extends StatefulWidget {
  const Mi10DocPreview({super.key});
  @override
  State<Mi10DocPreview> createState() => _Mi10DocPreviewState();
}
class _Mi10DocPreviewState extends State<Mi10DocPreview> {
  bool zoomed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => zoomed = !zoomed),
      child: AnimatedScale(
        scale: zoomed ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 220),
        child: Container(
          width: 44,
          height: 54,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 14,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFFF43F5E),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),
              Container(height: 3, width: 28, color: const Color(0xFFE5E7EB)),
              const SizedBox(height: 4),
              Container(height: 3, width: 24, color: const Color(0xFFE5E7EB)),
              const SizedBox(height: 4),
              Container(height: 3, width: 20, color: const Color(0xFFE5E7EB)),
            ],
          ),
        ),
      ),
    );
  }
}

// 11. Dot Loader
class Mi11DotLoader extends StatefulWidget {
  const Mi11DotLoader({super.key});
  @override
  State<Mi11DotLoader> createState() => _Mi11DotLoaderState();
}
class _Mi11DotLoaderState extends State<Mi11DotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFF4F46E5),
      const Color(0xFFF43F5E),
      const Color(0xFFF97316),
    ];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final dy =
                math.sin((_c.value * 2 * math.pi) - (i * 0.9)) * 4.5;
            return Transform.translate(
              offset: Offset(0, dy),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// 12. Skeleton
class Mi12Skeleton extends StatefulWidget {
  const Mi12Skeleton({super.key});
  @override
  State<Mi12Skeleton> createState() => _Mi12SkeletonState();
}
class _Mi12SkeletonState extends State<Mi12Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
      child: SizedBox(
        width: 86,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const CircleAvatar(
                    radius: 7, backgroundColor: Color(0xFFD1D5DB)),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    children: [
                      Container(height: 4, color: const Color(0xFFE5E7EB)),
                      const SizedBox(height: 3),
                      Container(height: 4, color: const Color(0xFFF3F4F6)),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// 13. Send Button
class Mi13SendButton extends StatefulWidget {
  final VoidCallback? onPressed;
  const Mi13SendButton({super.key, this.onPressed});
  @override
  State<Mi13SendButton> createState() => _Mi13SendButtonState();
}
class _Mi13SendButtonState extends State<Mi13SendButton> {
  bool sent = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => sent = !sent);
        widget.onPressed?.call();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: sent ? const Color(0xFF10B981) : const Color(0xFF4F46E5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(sent ? Icons.check_rounded : Icons.send_rounded,
                color: Colors.white, size: 14),
            const SizedBox(width: 5),
            Text(
              sent ? 'Sent' : 'Send',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

// 14. Menu -> Close
class Mi14MenuClose extends StatefulWidget {
  const Mi14MenuClose({super.key});
  @override
  State<Mi14MenuClose> createState() => _Mi14MenuCloseState();
}
class _Mi14MenuCloseState extends State<Mi14MenuClose>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260), value: 1.0);
  bool isClose = true;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => isClose = !isClose);
        isClose ? _c.forward() : _c.reverse();
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF43F5E),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: AnimatedIcon(
            icon: AnimatedIcons.menu_close,
            progress: _c,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}

// 15. Search Expand
class Mi15SearchExpand extends StatefulWidget {
  const Mi15SearchExpand({super.key});
  @override
  State<Mi15SearchExpand> createState() => _Mi15SearchExpandState();
}
class _Mi15SearchExpandState extends State<Mi15SearchExpand> {
  bool expanded = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => expanded = !expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: expanded ? 96 : 38,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF4F46E5), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_rounded,
                size: 16, color: Color(0xFF1F2937)),
            if (expanded) ...[
              const SizedBox(width: 4),
              const Flexible(
                child: Text(
                  'design|',
                  overflow: TextOverflow.clip,
                  maxLines: 1,
                  style: TextStyle(fontSize: 10.5, color: Color(0xFF374151)),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

// 16. Notification
class Mi16Notification extends StatefulWidget {
  const Mi16Notification({super.key});
  @override
  State<Mi16Notification> createState() => _Mi16NotificationState();
}
class _Mi16NotificationState extends State<Mi16Notification> {
  int count = 3;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => count = count >= 9 ? 1 : count + 1),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.notifications_none_rounded,
                color: Color(0xFFF59E0B), size: 24),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }
}

// 17. Star Rating
class Mi17StarRating extends StatefulWidget {
  const Mi17StarRating({super.key});
  @override
  State<Mi17StarRating> createState() => _Mi17StarRatingState();
}
class _Mi17StarRatingState extends State<Mi17StarRating> {
  int rating = 5;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return GestureDetector(
          onTap: () => setState(() => rating = i + 1),
          child: Icon(
            Icons.star_rounded,
            size: 18,
            color: i < rating
                ? const Color(0xFFFBBF24)
                : const Color(0xFFE5E7EB),
          ),
        );
      }),
    );
  }
}

// 18. Range Slider
class Mi18RangeSlider extends StatefulWidget {
  const Mi18RangeSlider({super.key});
  @override
  State<Mi18RangeSlider> createState() => _Mi18RangeSliderState();
}
class _Mi18RangeSliderState extends State<Mi18RangeSlider> {
  double val = 32;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '${val.round()}',
            style: const TextStyle(
                color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 24,
          width: 100,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: const Color(0xFFF43F5E),
              inactiveTrackColor: const Color(0xFFE5E7EB),
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: val,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => val = v),
            ),
          ),
        ),
      ],
    );
  }
}

// 19. Tab Switch
class Mi19TabSwitch extends StatefulWidget {
  const Mi19TabSwitch({super.key});
  @override
  State<Mi19TabSwitch> createState() => _Mi19TabSwitchState();
}
class _Mi19TabSwitchState extends State<Mi19TabSwitch> {
  int idx = 1;
  final labels = ['Day', 'Week', 'Year'];
  final heights = [
    [12.0, 18.0, 10.0, 22.0, 14.0],
    [16.0, 11.0, 22.0, 18.0, 24.0],
    [22.0, 25.0, 16.0, 26.0, 20.0],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final active = idx == i;
              return GestureDetector(
                onTap: () => setState(() => idx = i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: active ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active
                          ? const Color(0xFF111827)
                          : const Color(0xFF6B7280),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(5, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: 7,
              height: heights[idx][i],
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// 20. Grid <-> List
class Mi20GridList extends StatefulWidget {
  const Mi20GridList({super.key});
  @override
  State<Mi20GridList> createState() => _Mi20GridListState();
}
class _Mi20GridListState extends State<Mi20GridList> {
  bool isGrid = false;
  final colors = [
    const Color(0xFF3B82F6),
    const Color(0xFF06B6D4),
    const Color(0xFF8B5CF6),
    const Color(0xFFEC4899),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => isGrid = !isGrid),
      child: SizedBox(
        width: 56,
        height: 46,
        child: isGrid
            ? Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: colors
                    .map((c) => Container(
                          width: 22,
                          height: 18,
                          decoration: BoxDecoration(
                              color: c, borderRadius: BorderRadius.circular(5)),
                        ))
                    .toList(),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: colors
                    .map((c) => Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          width: 48,
                          height: 7,
                          decoration: BoxDecoration(
                              color: c, borderRadius: BorderRadius.circular(4)),
                        ))
                    .toList(),
              ),
      ),
    );
  }
}

// 21. Ripple Tap
class Mi21RippleTap extends StatelessWidget {
  final VoidCallback? onTap;
  const Mi21RippleTap({super.key, this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF43F5E),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(14),
        splashColor: Colors.white.withValues(alpha: 0.45),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            'Tap me',
            style: TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

// 22. Accordion
class Mi22Accordion extends StatefulWidget {
  const Mi22Accordion({super.key});
  @override
  State<Mi22Accordion> createState() => _Mi22AccordionState();
}
class _Mi22AccordionState extends State<Mi22Accordion> {
  bool open = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => open = !open),
      child: Container(
        width: 88,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                        color: const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(2))),
                Icon(
                  open
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 14,
                ),
              ],
            ),
            if (open) ...[
              const SizedBox(height: 6),
              Container(width: 60, height: 3, color: const Color(0xFFD1D5DB)),
              const SizedBox(height: 4),
              Container(width: 38, height: 3, color: const Color(0xFFF59E0B)),
            ]
          ],
        ),
      ),
    );
  }
}

// 23. Modal Pop
class Mi23ModalPop extends StatefulWidget {
  const Mi23ModalPop({super.key});
  @override
  State<Mi23ModalPop> createState() => _Mi23ModalPopState();
}
class _Mi23ModalPopState extends State<Mi23ModalPop> {
  bool popped = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => popped = !popped),
      child: Container(
        width: 58,
        height: 64,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF9CA3AF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: AnimatedScale(
            scale: popped ? 1.0 : 0.7,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                      radius: 8, backgroundColor: Color(0xFF10B981)),
                  const SizedBox(height: 5),
                  Container(
                    height: 8,
                    width: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// 24. Toast
class Mi24Toast extends StatefulWidget {
  const Mi24Toast({super.key});
  @override
  State<Mi24Toast> createState() => _Mi24ToastState();
}
class _Mi24ToastState extends State<Mi24Toast> {
  bool show = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => show = !show),
      child: Container(
        width: 62,
        height: 64,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            AnimatedOpacity(
              opacity: show ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 220),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        color: Color(0xFF10B981), size: 9),
                    SizedBox(width: 3),
                    Text('Saved',
                        style: TextStyle(color: Colors.white, fontSize: 7.5)),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Container(height: 16, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// 25. Avatar Stack
class Mi25AvatarStack extends StatefulWidget {
  const Mi25AvatarStack({super.key});
  @override
  State<Mi25AvatarStack> createState() => _Mi25AvatarStackState();
}
class _Mi25AvatarStackState extends State<Mi25AvatarStack> {
  bool spread = false;
  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFB923C),
      const Color(0xFF60A5FA),
      const Color(0xFFF472B6),
    ];
    return GestureDetector(
      onTap: () => setState(() => spread = !spread),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(3, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: EdgeInsets.only(left: i == 0 ? 0 : (spread ? 2 : 0)),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: colors[i],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            );
          }),
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Color(0xFF1F2937),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('+5',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 7.5,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// 26. Charging
class Mi26Charging extends StatefulWidget {
  const Mi26Charging({super.key});
  @override
  State<Mi26Charging> createState() => _Mi26ChargingState();
}
class _Mi26ChargingState extends State<Mi26Charging> {
  bool full = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => full = !full),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 24,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF1F2937), width: 2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: full ? 39 : 22,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const Icon(Icons.bolt_rounded,
                        color: Colors.white, size: 14),
                  ],
                ),
              ),
              Container(
                width: 3,
                height: 9,
                margin: const EdgeInsets.only(left: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(full ? '99%' : '54%',
              style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF374151))),
        ],
      ),
    );
  }
}

// 27. Equalizer
class Mi27Equalizer extends StatefulWidget {
  const Mi27Equalizer({super.key});
  @override
  State<Mi27Equalizer> createState() => _Mi27EqualizerState();
}
class _Mi27EqualizerState extends State<Mi27Equalizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 750))
    ..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFF8B5CF6),
      const Color(0xFF3B82F6),
      const Color(0xFFF97316),
      const Color(0xFFFBBF24),
      const Color(0xFFEC4899),
    ];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(5, (i) {
            final h = 10 +
                (math.sin((_c.value * math.pi) + i * 1.1).abs() * 24);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: 6,
              height: h,
              decoration: BoxDecoration(
                color: colors[i],
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        );
      },
    );
  }
}

// 28. Play / Pause
class Mi28PlayPause extends StatefulWidget {
  const Mi28PlayPause({super.key});
  @override
  State<Mi28PlayPause> createState() => _Mi28PlayPauseState();
}
class _Mi28PlayPauseState extends State<Mi28PlayPause> {
  bool playing = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => playing = !playing),
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          color: Color(0xFFF97316),
          shape: BoxShape.circle,
        ),
        child: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

// 29. Stepper
class Mi29Stepper extends StatefulWidget {
  const Mi29Stepper({super.key});
  @override
  State<Mi29Stepper> createState() => _Mi29StepperState();
}
class _Mi29StepperState extends State<Mi29Stepper> {
  int value = 5;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => setState(() => value = math.max(0, value - 1)),
            child: const CircleAvatar(
              radius: 11,
              backgroundColor: Color(0xFFE5E7EB),
              child: Icon(Icons.remove, size: 13, color: Color(0xFF374151)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('$value',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          GestureDetector(
            onTap: () => setState(() => value++),
            child: const CircleAvatar(
              radius: 11,
              backgroundColor: Color(0xFF4F46E5),
              child: Icon(Icons.add, size: 13, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// 30. Progress Ring
class Mi30ProgressRing extends StatefulWidget {
  final double? progress;
  const Mi30ProgressRing({super.key, this.progress});
  @override
  State<Mi30ProgressRing> createState() => _Mi30ProgressRingState();
}
class _Mi30ProgressRingState extends State<Mi30ProgressRing> {
  double _local = 0.29;
  @override
  Widget build(BuildContext context) {
    final p = (widget.progress ?? _local).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: () => setState(() => _local = _local >= 0.9 ? 0.29 : _local + 0.25),
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: p,
              strokeWidth: 4.5,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF6366F1)),
            ),
            Text('${(p * 100).round()}%',
                style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

// 31. Card Flip
class Mi31CardFlip extends StatefulWidget {
  const Mi31CardFlip({super.key});
  @override
  State<Mi31CardFlip> createState() => _Mi31CardFlipState();
}
class _Mi31CardFlipState extends State<Mi31CardFlip> {
  bool flipped = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => flipped = !flipped),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: flipped ? math.pi : 0),
        duration: const Duration(milliseconds: 420),
        builder: (context, angle, _) {
          final isBack = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: Container(
              width: 78,
              height: 48,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isBack
                      ? [const Color(0xFF1F2937), const Color(0xFF4B5563)]
                      : [const Color(0xFF3B82F6), const Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: isBack
                  ? const Center(
                      child: Text('CVV 842',
                          style: TextStyle(color: Colors.white, fontSize: 9)))
                  : Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        width: 14,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBBF24),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}

// 32. Drag to Sort
class Mi32DragToSort extends StatefulWidget {
  const Mi32DragToSort({super.key});
  @override
  State<Mi32DragToSort> createState() => _Mi32DragToSortState();
}
class _Mi32DragToSortState extends State<Mi32DragToSort> {
  final List<Color> items = [
    const Color(0xFF06B6D4),
    const Color(0xFFF43F5E),
    const Color(0xFFFBBF24),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          final first = items.removeAt(0);
          items.add(first);
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(items.length, (i) {
          return Container(
            width: 82,
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: i == 1
                    ? const Color(0xFFF472B6)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Row(
              children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color: items[i],
                        borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 6),
                Expanded(
                    child: Container(height: 3, color: const Color(0xFFD1D5DB))),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// 33. Swipe Delete
class Mi33SwipeDelete extends StatefulWidget {
  const Mi33SwipeDelete({super.key});
  @override
  State<Mi33SwipeDelete> createState() => _Mi33SwipeDeleteState();
}
class _Mi33SwipeDeleteState extends State<Mi33SwipeDelete> {
  bool swiped = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => swiped = !swiped),
      child: Container(
        width: 90,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.delete_outline_rounded,
                    color: Colors.white, size: 16),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 240),
              left: swiped ? -26 : 0,
              top: 0,
              bottom: 0,
              width: 90,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        width: 44, height: 3, color: const Color(0xFFD1D5DB)),
                    const SizedBox(height: 4),
                    Container(
                        width: 28, height: 3, color: const Color(0xFFE5E7EB)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 34. Typing...
class Mi34Typing extends StatelessWidget {
  const Mi34Typing({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text('Are you there?',
              style: TextStyle(color: Colors.white, fontSize: 8.5)),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(radius: 2, backgroundColor: Color(0xFF6B7280)),
              SizedBox(width: 3),
              CircleAvatar(radius: 2, backgroundColor: Color(0xFF9CA3AF)),
              SizedBox(width: 3),
              CircleAvatar(radius: 2, backgroundColor: Color(0xFF9CA3AF)),
            ],
          ),
        ),
      ],
    );
  }
}

// 35. Float Label
class Mi35FloatLabel extends StatelessWidget {
  const Mi35FloatLabel({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 88,
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF4F46E5), width: 1.5),
          ),
          child: const Text('hi@ui.co|',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        ),
        Positioned(
          top: -6,
          left: 8,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: const Text('Email',
                style: TextStyle(
                    fontSize: 7.5,
                    color: Color(0xFF4F46E5),
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// 36. Carousel
class Mi36Carousel extends StatefulWidget {
  const Mi36Carousel({super.key});
  @override
  State<Mi36Carousel> createState() => _Mi36CarouselState();
}
class _Mi36CarouselState extends State<Mi36Carousel> {
  int page = 0;
  final gradients = [
    [const Color(0xFF10B981), const Color(0xFF34D399)],
    [const Color(0xFF6366F1), const Color(0xFF818CF8)],
    [const Color(0xFFF59E0B), const Color(0xFFFBBF24)],
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => page = (page + 1) % 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            width: 78,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradients[page]),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: page == i ? 10 : 4,
                height: 4,
                decoration: BoxDecoration(
                  color: page == i
                      ? const Color(0xFF10B981)
                      : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// 37. Connected
class Mi37Connected extends StatefulWidget {
  const Mi37Connected({super.key});
  @override
  State<Mi37Connected> createState() => _Mi37ConnectedState();
}
class _Mi37ConnectedState extends State<Mi37Connected> {
  bool connected = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => connected = !connected),
      child: Icon(
        connected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
        color: connected ? const Color(0xFF10B981) : const Color(0xFF9CA3AF),
        size: 36,
      ),
    );
  }
}

// 38. Unlock
class Mi38Unlock extends StatefulWidget {
  const Mi38Unlock({super.key});
  @override
  State<Mi38Unlock> createState() => _Mi38UnlockState();
}
class _Mi38UnlockState extends State<Mi38Unlock> {
  bool unlocked = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => unlocked = !unlocked),
      child: Icon(
        unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
        color: unlocked ? const Color(0xFF10B981) : const Color(0xFFF43F5E),
        size: 36,
      ),
    );
  }
}

// 39. Trash
class Mi39Trash extends StatefulWidget {
  const Mi39Trash({super.key});
  @override
  State<Mi39Trash> createState() => _Mi39TrashState();
}
class _Mi39TrashState extends State<Mi39Trash> {
  bool active = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => active = !active),
      child: AnimatedRotation(
        turns: active ? -0.05 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: Icon(
          Icons.delete_outline_rounded,
          color: active ? const Color(0xFFEF4444) : const Color(0xFF1F2937),
          size: 36,
        ),
      ),
    );
  }
}

// 40. Copy
class Mi40Copy extends StatefulWidget {
  const Mi40Copy({super.key});
  @override
  State<Mi40Copy> createState() => _Mi40CopyState();
}
class _Mi40CopyState extends State<Mi40Copy> {
  bool copied = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => copied = !copied),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: copied ? const Color(0xFFECFDF5) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: copied ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(copied ? Icons.check_rounded : Icons.copy_rounded,
                size: 13,
                color: copied
                    ? const Color(0xFF10B981)
                    : const Color(0xFF374151)),
            const SizedBox(width: 4),
            Text(
              copied ? 'Copied!' : 'Copy',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: copied
                    ? const Color(0xFF10B981)
                    : const Color(0xFF374151),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 41. Day / Night
class Mi41DayNight extends StatefulWidget {
  const Mi41DayNight({super.key});
  @override
  State<Mi41DayNight> createState() => _Mi41DayNightState();
}
class _Mi41DayNightState extends State<Mi41DayNight> {
  bool night = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => night = !night),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 60,
        height: 32,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: night ? const Color(0xFF1E1B4B) : const Color(0xFF60A5FA),
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          alignment: night ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: night ? const Color(0xFFE5E7EB) : const Color(0xFFFBBF24),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

// 42. Bar Chart
class Mi42BarChart extends StatefulWidget {
  const Mi42BarChart({super.key});
  @override
  State<Mi42BarChart> createState() => _Mi42BarChartState();
}
class _Mi42BarChartState extends State<Mi42BarChart> {
  bool alt = false;
  @override
  Widget build(BuildContext context) {
    final heights = alt ? [34.0, 22.0, 38.0, 28.0] : [22.0, 36.0, 28.0, 40.0];
    final colors = [
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];
    return GestureDetector(
      onTap: () => setState(() => alt = !alt),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(4, (i) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 9,
            height: heights[i],
            decoration: BoxDecoration(
              color: colors[i],
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }
}
