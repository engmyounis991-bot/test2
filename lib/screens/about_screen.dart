import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_info.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launch(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حول البرنامج')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 10),
          Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  gradient: kHeaderGradient, shape: BoxShape.circle),
              child: const Icon(Icons.receipt_long,
                  size: 48, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(AppInfo.appName,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          Center(
            child: Text('الإصدار ${AppInfo.version}',
                style: const TextStyle(color: Colors.grey)),
          ),
          const SizedBox(height: 28),
          const Text('المطوّر',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('الاسم'),
                  subtitle: const Text(AppInfo.developerName),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('البريد الإلكتروني'),
                  subtitle: const Text(AppInfo.developerEmail),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () =>
                      _launch(Uri.parse('mailto:${AppInfo.developerEmail}')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: const Text('الهاتف'),
                  subtitle: const Text(AppInfo.developerPhone),
                  trailing: const Icon(Icons.call, size: 18),
                  onTap: () => _launch(
                      Uri.parse('tel:${AppInfo.developerPhone}')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.chat, color: Color(0xFF25D366)),
                  title: const Text('واتساب (طلب تحديث / دعم)'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _launch(Uri.parse(
                      'https://wa.me/${normalizePhone(AppInfo.developerPhone)}')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'لطلب تحديث أو تعديل على البرنامج، تواصل مع المطوّر عبر الوسائل أعلاه.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
