import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../services/database_helper.dart';
import '../../widgets/code_snippet_box.dart';
import '../../widgets/micro_interactions/micro_interactions.dart';

class UiShowcaseScreen extends StatefulWidget {
  final String? filterCourseCode;

  const UiShowcaseScreen({
    super.key,
    this.filterCourseCode,
  });

  @override
  State<UiShowcaseScreen> createState() => _UiShowcaseScreenState();
}

class _UiShowcaseScreenState extends State<UiShowcaseScreen> {
  List<UiShowcaseItemModel> _allEnabledItems = [];
  bool _loading = true;
  bool _showAllCourses = false;

  @override
  void initState() {
    super.initState();
    _loadShowcaseItems();
  }

  Future<void> _loadShowcaseItems() async {
    final rows =
        await DatabaseHelper.instance.getUiShowcaseItems(onlyEnabled: true);
    if (!mounted) return;
    setState(() {
      _allEnabledItems = rows;
      _loading = false;
    });
  }

  List<UiShowcaseItemModel> get _visibleItems {
    final code = widget.filterCourseCode?.trim();
    if (code == null || code.isEmpty || _showAllCourses) {
      return _allEnabledItems;
    }
    final filtered = _allEnabledItems
        .where((item) => item.linkedCourses.contains(code))
        .toList();
    return filtered.isNotEmpty ? filtered : _allEnabledItems;
  }

  void _showCodeAndExplanationSheet(UiShowcaseItemModel item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.cyberCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.45,
        maxChildSize: 0.9,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.softGold,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.champagneGold),
                  ),
                  child: Text(
                    item.category,
                    style: AppTheme.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.midnightNavy,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '60 FPS • Pure Flutter',
                  style: AppTheme.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldPass,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: AppTheme.jakarta(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : AppColors.midnightNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.description.isNotEmpty
                  ? item.description
                  : 'Komponen micro-interaction interaktif 60fps menggunakan widget animasi bawaan Flutter SDK tanpa package eksternal.',
              style: AppTheme.jakarta(
                fontSize: 13.5,
                height: 1.5,
                color: isDark ? Colors.white70 : AppColors.slateMuted,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 130,
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.midnightNavy, width: 1.2),
              ),
              child: Center(
                child: buildMicroInteractionByKey(item.widgetKey),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Implementasi Kode Sumber (Dart)',
              style: AppTheme.jakarta(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.midnightNavy,
              ),
            ),
            const SizedBox(height: 8),
            CodeSnippetBox(
              code: item.codeSnippet.isNotEmpty
                  ? item.codeSnippet
                  : '// Widget: ${item.title}\nbuildMicroInteractionByKey(\'${item.widgetKey}\');',
              language: 'dart',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _visibleItems;
    final hasCourseFilter = widget.filterCourseCode != null &&
        widget.filterCourseCode!.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.midnightNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UI Micro-interactions Lab',
              style: AppTheme.jakarta(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            Text(
              hasCourseFilter && !_showAllCourses
                  ? 'Praktikum Terkait Mata Kuliah • ${items.length} Widget'
                  : '7 Komponen Interaktif 60fps • Pure Flutter',
              style: AppTheme.jakarta(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.champagneGold,
              ),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.midnightNavy,
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: AppColors.champagneGold, width: 1.3),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.touch_app_rounded,
                        color: AppColors.champagneGold,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ketuk atau geser langsung setiap kartu untuk menguji animasi 60fps, lalu tekan ikon kode (</>) untuk mempelajari implementasinya.',
                          style: AppTheme.jakarta(
                            fontSize: 12,
                            height: 1.4,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasCourseFilter) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () =>
                          setState(() => _showAllCourses = !_showAllCourses),
                      icon: Icon(
                        _showAllCourses
                            ? Icons.filter_alt_rounded
                            : Icons.grid_view_rounded,
                        size: 16,
                      ),
                      label: Text(
                        _showAllCourses
                            ? 'Filter Sesuai Mata Kuliah'
                            : 'Tampilkan Semua (${_allEnabledItems.length})',
                        style: AppTheme.jakarta(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ] else
                  const SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'Belum ada komponen UI Showcase yang diaktifkan oleh Admin.',
                        textAlign: TextAlign.center,
                        style: AppTheme.jakarta(
                          fontSize: 13.5,
                          color: AppColors.slateMuted,
                        ),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? AppColors.champagneGold
                                : AppColors.midnightNavy,
                            width: 1.3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2.5),
                                  decoration: BoxDecoration(
                                    color: AppColors.softGold,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '0${index + 1}',
                                    style: AppTheme.mono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.midnightNavy,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      _showCodeAndExplanationSheet(item),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.code_rounded,
                                      size: 16,
                                      color: AppColors.midnightNavy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Center(
                                child:
                                    buildMicroInteractionByKey(item.widgetKey),
                              ),
                            ),
                            const Divider(height: 12, thickness: 1),
                            Text(
                              item.title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.jakarta(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.midnightNavy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.category,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.jakarta(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slateMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}
