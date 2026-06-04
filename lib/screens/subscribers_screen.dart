import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../models/subscriber.dart';
import '../services/config_service.dart';
import '../services/database_helper.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import '../utils/receipt.dart';
import 'subscriber_form_screen.dart';

class SubscribersScreen extends StatefulWidget {
  const SubscribersScreen({super.key});
  @override
  State<SubscribersScreen> createState() => _SubscribersScreenState();
}

class _SubscribersScreenState extends State<SubscribersScreen> {
  List<Subscriber> _all = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await DatabaseHelper.instance.getAll();
    if (!mounted) return;
    setState(() {
      _all = data;
      _loading = false;
    });
  }

  List<Subscriber> get _filtered {
    final q = _query.trim();
    if (q.isEmpty) return _all;
    return _all.where((s) {
      if (s.name.contains(q) ||
          s.phone.contains(q) ||
          s.category.contains(q)) return true;
      return s.customValues.values.any((v) => v.contains(q));
    }).toList();
  }

  double get _totalDebt => _all.fold(0.0, (sum, s) => sum + s.totalDebt);

  Future<void> _openForm([Subscriber? s]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => SubscriberFormScreen(subscriber: s)),
    );
    if (changed == true) _load();
  }

  Future<void> _share(AppConfig cfg, Subscriber s) async {
    if (s.phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا يوجد رقم هاتف لهذا المشترك')));
      return;
    }
    final ok = await sendWhatsApp(cfg, s);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح واتساب')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppConfig>(
      valueListenable: appConfig,
      builder: (context, cfg, _) {
        final list = _filtered;
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.person_add),
            label: const Text('مشترك جديد'),
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    _header(cfg),
                    _searchBar(),
                    Expanded(
                      child: list.isEmpty
                          ? _empty()
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 90),
                              itemCount: list.length,
                              itemBuilder: (_, i) => _card(cfg, list[i]),
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _header(AppConfig cfg) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
        decoration: const BoxDecoration(gradient: kHeaderGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cfg.businessName.isEmpty ? 'المشتركون' : cfg.businessName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat('المشتركون', '${_all.length}'),
                  const SizedBox(width: 12),
                  _stat('مجموع الديون', money(_totalDebt, cfg.currency)),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _stat(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );

  Widget _searchBar() => Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'بحث بالاسم أو الهاتف أو الفئة',
            prefixIcon: const Icon(Icons.search),
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      );

  Widget _empty() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.group_add, size: 56, color: Colors.grey),
            SizedBox(height: 10),
            Text('لا يوجد مشتركون بعد — أضف أول مشترك'),
          ],
        ),
      );

  Widget _card(AppConfig cfg, Subscriber s) {
    final hasDebt = s.totalDebt > 0;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: () => _openForm(s),
        title: Row(
          children: [
            Expanded(
                child: Text(s.name,
                    style: const TextStyle(fontWeight: FontWeight.bold))),
            if (s.category.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: s.category == 'ذهبي' ? kGold : kSeed,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(s.category,
                    style:
                        const TextStyle(color: Colors.white, fontSize: 11)),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            hasDebt
                ? 'الدين: ${money(s.totalDebt, cfg.currency)}'
                : 'مسدّد بالكامل',
            style: TextStyle(
              color: hasDebt ? Colors.red.shade600 : Colors.green.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.send, color: Color(0xFF25D366)),
          tooltip: 'إرسال الوصل عبر واتساب',
          onPressed: () => _share(cfg, s),
        ),
      ),
    );
  }
}
