import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/app_models.dart';
import '../../services/database_helper.dart';
import '../../widgets/micro_interactions/micro_interactions.dart';

class AdminUiShowcaseTab extends StatefulWidget {
  const AdminUiShowcaseTab({super.key});

  @override
  State<AdminUiShowcaseTab> createState() => _AdminUiShowcaseTabState();
}

class _AdminUiShowcaseTabState extends State<AdminUiShowcaseTab> {
  List<UiShowcaseItemModel> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final rows = await DatabaseHelper.instance.getUiShowcaseItems();
    if (!mounted) return;
    setState(() {
      _items = rows;
      _loading = false;
    });
  }

  void _openEditDialog(UiShowcaseItemModel item) {
    final descCtrl = TextEditingController(text: item.description);
    final codeCtrl = TextEditingController(text: item.codeSnippet);
    final coursesCtrl = TextEditingController(text: item.linkedCoursesCsv);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sunting Widget: ${item.title}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: coursesCtrl,
                decoration: const InputDecoration(
                    labelText: 'Kode MK Terkait (Pisahkan Koma)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration:
                    const InputDecoration(labelText: 'Catatan Penjelasan'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: codeCtrl,
                maxLines: 5,
                decoration:
                    const InputDecoration(labelText: 'Snippet Kode Dart'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await DatabaseHelper.instance.updateUiShowcaseItem(
                item.copyWith(
                  linkedCoursesCsv: coursesCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  codeSnippet: codeCtrl.text.trim(),
                ),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              await _reload();
            },
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Lab UI/UX • Kontrol Modul Praktikum Interaktif',
          style: AppTheme.jakarta(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          'Uji langsung 7 micro-interaction di bawah, atur status tayang mahasiswa, dan perbarui snippet kode.',
          style:
              AppTheme.jakarta(fontSize: 12.5, color: AppColors.slateMuted),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.80,
          ),
          itemBuilder: (context, idx) {
            final item = _items[idx];
            final active = item.isEnabled == 1;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.champagneGold : Colors.grey.shade300,
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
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
                      Switch.adaptive(
                        value: active,
                        activeThumbColor: AppColors.midnightNavy,
                        onChanged: (val) async {
                          if (item.id == null) return;
                          await DatabaseHelper.instance
                              .toggleUiShowcaseItem(item.id!, val);
                          await _reload();
                        },
                      ),
                      IconButton(
                        tooltip: 'Edit Penjelasan & Kode',
                        onPressed: () => _openEditDialog(item),
                        icon: const Icon(Icons.edit_note_rounded,
                            color: Color(0xFF0F203E)),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: buildMicroInteractionByKey(item.widgetKey),
                    ),
                  ),
                  Text(
                    item.title,
                    style: AppTheme.jakarta(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F203E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    active ? 'Tayang di Mahasiswa' : 'Disembunyikan',
                    style: AppTheme.jakarta(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.emeraldPass : Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
