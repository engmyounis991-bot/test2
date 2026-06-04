import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../services/config_service.dart';
import '../utils/formatters.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  Future<void> _edit(BuildContext context, {Category? cat, int? index}) async {
    final nameC = TextEditingController(text: cat?.name ?? '');
    final priceC =
        TextEditingController(text: cat == null || cat.price == 0 ? '' : num0(cat.price));
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(cat == null ? 'إضافة فئة' : 'تعديل فئة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: 'اسم الفئة'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'السعر'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حفظ')),
        ],
      ),
    );
    if (ok == true && nameC.text.trim().isNotEmpty) {
      await ConfigService.update((c) {
        final newCat = Category(
            name: nameC.text.trim(),
            price: double.tryParse(priceC.text.trim()) ?? 0);
        if (index == null) {
          c.categories.add(newCat);
        } else {
          c.categories[index] = newCat;
        }
      });
    }
  }

  Future<void> _delete(BuildContext context, int index) async {
    await ConfigService.update((c) => c.categories.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppConfig>(
      valueListenable: appConfig,
      builder: (context, cfg, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('الفئات')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _edit(context),
            child: const Icon(Icons.add),
          ),
          body: cfg.categories.isEmpty
              ? const Center(child: Text('لا توجد فئات — أضف فئة'))
              : ListView.builder(
                  itemCount: cfg.categories.length,
                  itemBuilder: (_, i) {
                    final c = cfg.categories[i];
                    return ListTile(
                      title: Text(c.name),
                      subtitle: Text(c.price == 0
                          ? 'بدون سعر ثابت'
                          : money(c.price, cfg.currency)),
                      onTap: () => _edit(context, cat: c, index: i),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _delete(context, i),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
