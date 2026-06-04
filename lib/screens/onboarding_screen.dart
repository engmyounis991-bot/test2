import 'package:flutter/material.dart';
import '../app_info.dart';
import '../models/app_config.dart';
import '../services/config_service.dart';
import '../theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _step = 0;
  AppConfig _draft = AppConfig.template('other');

  final _name = TextEditingController();
  final _owner = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _footer = TextEditingController();
  final _unit = TextEditingController(text: 'وحدة');

  final _types = const {
    'generator': ['مولّدة كهرباء', Icons.bolt],
    'gym': ['نادي رياضي', Icons.fitness_center],
    'internet': ['اشتراكات إنترنت', Icons.wifi],
    'shop': ['محل / متجر', Icons.storefront],
    'other': ['أخرى', Icons.dashboard_customize],
  };

  void _selectType(String type) {
    setState(() {
      _draft = AppConfig.template(type);
      _unit.text = _draft.unitLabel;
    });
    _next();
  }

  void _next() {
    if (_step < 2) {
      _page.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _back() {
    if (_step > 0) {
      _page.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  Future<void> _finish() async {
    _draft
      ..businessName = _name.text.trim()
      ..ownerName = _owner.text.trim()
      ..phone = _phone.text.trim()
      ..location = _location.text.trim()
      ..receiptFooter = _footer.text.trim()
      ..unitLabel = _unit.text.trim().isEmpty ? 'وحدة' : _unit.text.trim()
      ..setupComplete = true;
    appConfig.value = _draft;
    await ConfigService.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                children: [_stepType(), _stepInfo(), _stepPricing()],
              ),
            ),
            _navBar(),
          ],
        ),
      ),
    );
  }

  Widget _header() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        decoration: const BoxDecoration(gradient: kHeaderGradient),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppInfo.appName,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('لنُعدّ تطبيقك حسب مشروعك',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 14),
            Row(
              children: List.generate(3, (i) {
                final active = i <= _step;
                return Expanded(
                  child: Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: active ? Colors.white : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      );

  Widget _stepType() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('اختر نوع مشروعك',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._types.entries.map((e) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: kSeed.withOpacity(0.12),
                    child: Icon(e.value[1] as IconData, color: kSeed),
                  ),
                  title: Text(e.value[0] as String),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => _selectType(e.key),
                ),
              )),
        ],
      );

  Widget _stepInfo() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('معلومات المشروع',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _tf(_name, 'اسم المشروع (العنوان الرئيسي)'),
          _tf(_owner, 'اسم صاحب المحل (يظهر بنهاية الوصل)'),
          _tf(_phone, 'رقم الهاتف', type: TextInputType.phone),
          _tf(_location, 'الموقع / العنوان'),
          _tf(_footer, 'نص أسفل الوصل (اختياري)', maxLines: 2),
        ],
      );

  Widget _stepPricing() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('طريقة التسعير',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'flat',
                  groupValue: _draft.billingMode,
                  title: const Text('مبلغ ثابت للفئة'),
                  subtitle: const Text('مثل: اشتراك شهري بسعر محدد'),
                  onChanged: (v) =>
                      setState(() => _draft.billingMode = v ?? 'flat'),
                ),
                RadioListTile<String>(
                  value: 'perUnit',
                  groupValue: _draft.billingMode,
                  title: const Text('سعر × كمية'),
                  subtitle: const Text('مثل: سعر الأمبير × عدد الأمبيرات'),
                  onChanged: (v) =>
                      setState(() => _draft.billingMode = v ?? 'perUnit'),
                ),
              ],
            ),
          ),
          if (_draft.billingMode == 'perUnit')
            _tf(_unit, 'اسم الوحدة (مثل: أمبير)'),
          SwitchListTile(
            value: _draft.pricingFixed,
            title: const Text('أسعار الفئات ثابتة؟'),
            subtitle: const Text('عند التفعيل، اختيار الفئة يملأ السعر تلقائياً'),
            onChanged: (v) => setState(() => _draft.pricingFixed = v),
          ),
          const SizedBox(height: 8),
          const Text('الفئات وأسعارها',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._draft.categories.asMap().entries.map((e) => _categoryRow(e.key)),
          TextButton.icon(
            onPressed: () => setState(
                () => _draft.categories.add(Category(name: 'فئة جديدة'))),
            icon: const Icon(Icons.add),
            label: const Text('إضافة فئة'),
          ),
        ],
      );

  Widget _categoryRow(int i) {
    final cat = _draft.categories[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: cat.name,
              decoration: const InputDecoration(labelText: 'اسم الفئة'),
              onChanged: (v) => cat.name = v,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: cat.price == 0 ? '' : cat.price.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'السعر'),
              onChanged: (v) => cat.price = double.tryParse(v) ?? 0,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
            onPressed: () => setState(() => _draft.categories.removeAt(i)),
          ),
        ],
      ),
    );
  }

  Widget _navBar() => Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (_step > 0)
              OutlinedButton(onPressed: _back, child: const Text('رجوع')),
            const Spacer(),
            if (_step == 1)
              FilledButton(onPressed: _next, child: const Text('التالي')),
            if (_step == 2)
              FilledButton.icon(
                onPressed: _finish,
                icon: const Icon(Icons.check),
                label: const Text('إنهاء الإعداد'),
              ),
          ],
        ),
      );

  Widget _tf(TextEditingController c, String label,
          {TextInputType? type, int maxLines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: type,
          maxLines: maxLines,
          decoration: InputDecoration(labelText: label),
        ),
      );
}
