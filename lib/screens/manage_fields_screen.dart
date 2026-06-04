import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../services/config_service.dart';

class ManageFieldsScreen extends StatelessWidget {
  const ManageFieldsScreen({super.key});

  String _typeLabel(String t) {
    switch (t) {
      case 'number':
        return 'رقم';
      case 'date':
        return 'تاريخ';
      default:
        return 'نص';
    }
  }

  Future<void> _edit(BuildContext context, {FieldDef? field, int? index}) async {
    final labelC = TextEditingController(text: field?.label ?? '');
    String type = field?.type ?? 'text';
    bool showOnReceipt = field?.showOnReceipt ?? true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setSt) => AlertDialog(
          title: Text(field == null ? 'إضافة حقل' : 'تعديل حقل'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelC,
                decoration:
                    const InputDecoration(labelText: 'اسم الحقل (العنوان)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(labelText: 'نوع الحقل'),
                items: const [
                  DropdownMenuItem(value: 'text', child: Text('نص')),
                  DropdownMenuItem(value: 'number', child: Text('رقم')),
                  DropdownMenuItem(value: 'date', child: Text('تاريخ')),
                ],
                onChanged: (v) => setSt(() => type = v ?? 'text'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: showOnReceipt,
                title: const Text('يظهر بالوصل؟'),
                onChanged: (v) => setSt(() => showOnReceipt = v),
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
      ),
    );
    if (ok == true && labelC.text.trim().isNotEmpty) {
      await ConfigService.update((c) {
        final f = FieldDef(
          id: field?.id ??
              'f${DateTime.now().millisecondsSinceEpoch}',
          label: labelC.text.trim(),
          type: type,
          showOnReceipt: showOnReceipt,
        );
        if (index == null) {
          c.customFields.add(f);
        } else {
          c.customFields[index] = f;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppConfig>(
      valueListenable: appConfig,
      builder: (context, cfg, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('الحقول المخصّصة')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _edit(context),
            child: const Icon(Icons.add),
          ),
          body: cfg.customFields.isEmpty
              ? const Center(
                  child: Text('لا توجد حقول إضافية — أضف حقلاً مثل "رقم الكابينة"'))
              : ListView.builder(
                  itemCount: cfg.customFields.length,
                  itemBuilder: (_, i) {
                    final f = cfg.customFields[i];
                    return ListTile(
                      title: Text(f.label),
                      subtitle: Text(
                          '${_typeLabel(f.type)}${f.showOnReceipt ? ' • يظهر بالوصل' : ''}'),
                      onTap: () => _edit(context, field: f, index: i),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => ConfigService.update(
                            (c) => c.customFields.removeAt(i)),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
