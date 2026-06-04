import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../services/config_service.dart';
import 'business_info_screen.dart';
import 'manage_categories_screen.dart';
import 'manage_fields_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _themeLabel(String m) {
    switch (m) {
      case 'dark':
        return 'داكن';
      case 'light':
        return 'فاتح';
      default:
        return 'حسب النظام';
    }
  }

  Future<void> _pickTheme(BuildContext context, String current) async {
    final v = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('المظهر'),
        children: [
          for (final e in const {
            'system': 'حسب النظام',
            'light': 'فاتح',
            'dark': 'داكن'
          }.entries)
            RadioListTile<String>(
              value: e.key,
              groupValue: current,
              title: Text(e.value),
              onChanged: (val) => Navigator.pop(context, val),
            ),
        ],
      ),
    );
    if (v != null) {
      await ConfigService.update((c) => c.themeMode = v);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppConfig>(
      valueListenable: appConfig,
      builder: (context, cfg, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('الإعدادات')),
          body: ListView(
            children: [
              _item(context, Icons.store, 'معلومات المشروع',
                  cfg.businessName.isEmpty ? 'غير محدد' : cfg.businessName,
                  () => _go(context, const BusinessInfoScreen())),
              _item(context, Icons.category, 'الفئات',
                  '${cfg.categories.length} فئة',
                  () => _go(context, const ManageCategoriesScreen())),
              _item(context, Icons.dynamic_form, 'الحقول المخصّصة',
                  '${cfg.customFields.length} حقل',
                  () => _go(context, const ManageFieldsScreen())),
              _item(context, Icons.brightness_6, 'المظهر',
                  _themeLabel(cfg.themeMode),
                  () => _pickTheme(context, cfg.themeMode)),
              const Divider(),
              _item(context, Icons.info_outline, 'حول البرنامج', '',
                  () => _go(context, const AboutScreen())),
            ],
          ),
        );
      },
    );
  }

  void _go(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _item(BuildContext context, IconData icon, String title,
          String subtitle, VoidCallback onTap) =>
      ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      );
}
