import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_theme.dart';

class CodeSnippetBox extends StatelessWidget {
  final String code;
  final String language;

  const CodeSnippetBox({
    super.key,
    required this.code,
    this.language = 'dart',
  });

  List<TextSpan> _highlightSyntax(String source) {
    final keywords = RegExp(
      r'\b(void|int|double|bool|String|final|const|var|if|else|for|while|return|class|extends|super|async|await|SELECT|FROM|WHERE|INNER|JOIN|ON|GROUP|BY|HAVING|UPDATE|SET|def|import|print|true|false)\b',
    );
    final comments = RegExp(r'(//.*|#.*)');
    final strings = RegExp(r'''(["'].*?["'])''');

    final lines = source.split('\n');
    final spans = <TextSpan>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (comments.hasMatch(line.trimLeft())) {
        spans.add(TextSpan(
          text: '$line${i < lines.length - 1 ? '\n' : ''}',
          style: AppTheme.mono(
            fontSize: 12.5,
            color: const Color(0xFF86EFAC),
            height: 1.5,
          ),
        ));
        continue;
      }

      int currentIndex = 0;
      final matches = <RegExpMatch>[
        ...keywords.allMatches(line),
        ...strings.allMatches(line),
      ]..sort((a, b) => a.start.compareTo(b.start));

      for (final m in matches) {
        if (m.start < currentIndex) continue;
        if (m.start > currentIndex) {
          spans.add(TextSpan(
            text: line.substring(currentIndex, m.start),
            style: AppTheme.mono(
              fontSize: 12.5,
              color: const Color(0xFFF8FAFC),
              height: 1.5,
            ),
          ));
        }
        final token = line.substring(m.start, m.end);
        final isStr = token.startsWith('"') || token.startsWith("'");
        spans.add(TextSpan(
          text: token,
          style: AppTheme.mono(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isStr
                ? const Color(0xFFFDE047)
                : const Color(0xFF7DD3FC),
            height: 1.5,
          ),
        ));
        currentIndex = m.end;
      }

      if (currentIndex < line.length) {
        spans.add(TextSpan(
          text: line.substring(currentIndex),
          style: AppTheme.mono(
            fontSize: 12.5,
            color: const Color(0xFFF8FAFC),
            height: 1.5,
          ),
        ));
      }
      if (i < lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    if (code.trim().isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1428),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.champagneGold, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: AppColors.midnightNavy,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF132444),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                const Icon(Icons.terminal_rounded,
                    color: AppColors.champagneGold, size: 16),
                const SizedBox(width: 8),
                Text(
                  language.toUpperCase(),
                  style: AppTheme.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.champagneGold,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Kode program berhasil disalin!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.champagneGold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.copy_rounded,
                            size: 14, color: AppColors.midnightNavy),
                        const SizedBox(width: 4),
                        Text(
                          'Salin Kode',
                          style: AppTheme.jakarta(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(14),
            child: RichText(
              text: TextSpan(children: _highlightSyntax(code)),
            ),
          ),
        ],
      ),
    );
  }
}
