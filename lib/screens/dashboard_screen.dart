import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../models/subscriber.dart';
import '../services/config_service.dart';
import '../services/database_helper.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Subscriber> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.instance.getAll();
    if (!mounted) return;
    setState(() {
      _all = data;
      _loading = false;
    });
  }

  int get _expiringSoon {
    final now = DateTime.now();
    int n = 0;
    for (final s in _all) {
      if (s.expiryDate.isEmpty) continue;
      final d = DateTime.tryParse(s.expiryDate);
      if (d == null) continue;
      final diff = d.difference(now).inDays;
      if (diff >= 0 && diff <= 7) n++;
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppConfig>(
      valueListenable: appConfig,
      builder: (context, cfg, _) {
        final cur = cfg.currency;
        final totalAmount = _all.fold(0.0, (a, s) => a + s.amount);
        final totalReceived = _all.fold(0.0, (a, s) => a + s.amountReceived);
        final totalDebt = _all.fold(0.0, (a, s) => a + s.totalDebt);
        final indebted = _all.where((s) => s.totalDebt > 0).length;
        return Scaffold(
          appBar: AppBar(
            title: const Text('الإحصائيات'),
            actions: [
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
            ],
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _tile('عدد المشتركين', '${_all.length}',
                          Icons.people, kSeed),
                      _tile('إجمالي قيمة الاشتراكات',
                          money(totalAmount, cur), Icons.summarize, kSeed),
                      _tile('إجمالي المُحصّل', money(totalReceived, cur),
                          Icons.payments, Colors.green),
                      _tile('مجموع الديون', money(totalDebt, cur),
                          Icons.account_balance_wallet, Colors.red),
                      _tile('مشتركون عليهم ديون', '$indebted',
                          Icons.warning_amber, Colors.orange),
                      _tile('اشتراكات تنتهي خلال ٧ أيام', '$_expiringSoon',
                          Icons.event_busy, Colors.deepPurple),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _tile(String label, String value, IconData icon, Color color) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.14),
            child: Icon(icon, color: color),
          ),
          title: Text(label),
          trailing: Text(value,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      );
}
