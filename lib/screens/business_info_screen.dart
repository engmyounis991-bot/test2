import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../services/config_service.dart';

class BusinessInfoScreen extends StatefulWidget {
  const BusinessInfoScreen({super.key});
  @override
  State<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends State<BusinessInfoScreen> {
  late final TextEditingController _name, _owner, _phone, _location,
      _currency, _footer, _unit;
  late String _billingMode;
  late bool _pricingFixed;

  @override
  void initState() {
    super.initState();
    final c = appConfig.value;
    _name = TextEditingController(text: c.businessName);
    _owner = TextEditingController(text: c.ownerName);
    _phone = TextEditingController(text: c.phone);
    _location = TextEditingController(text: c.location);
    _currency = TextEditingController(text: c.currency);
    _footer = TextEditingController(text: c.receiptFooter);
    _unit = TextEditingController(text: c.unitLabel);
    _billingMode = c.billingMode;
    _pricingFixed = c.pricingFixed;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _owner,
      _phone,
      _location,
      _currency,
      _footer,
      _unit
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    await ConfigService.update((c) {
      c.businessName = _name.text.trim();
      c.ownerName = _owner.text.trim();
      c.phone = _phone.text.trim();
      c.location = _location.text.trim();
      c.currency =
          _currency.text.trim().isEmpty ? 'د.ع' : _currency.text.trim();
      c.receiptFooter = _footer.text.trim();
      c.unitLabel = _unit.text.trim().isEmpty ? 'وحدة' : _unit.text.trim();
      c.billingMode = _billingMode;
      c.pricingFixed = _pricingFixed;
    });
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم الحفظ')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معلومات المشروع')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tf(_name, 'اسم المشروع (العنوان الرئيسي)'),
          _tf(_owner, 'اسم صاحب المحل (بنهاية الوصل)'),
          _tf(_phone, 'رقم الهاتف', type: TextInputType.phone),
          _tf(_location, 'الموقع / العنوان'),
          _tf(_currency, 'العملة'),
          _tf(_footer, 'نص أسفل الوصل', maxLines: 2),
          const Divider(height: 28),
          const Text('التسعير', style: TextStyle(fontWeight: FontWeight.bold)),
          RadioListTile<String>(
            value: 'flat',
            groupValue: _billingMode,
            title: const Text('مبلغ ثابت للفئة'),
            onChanged: (v) => setState(() => _billingMode = v ?? 'flat'),
          ),
          RadioListTile<String>(
            value: 'perUnit',
            groupValue: _billingMode,
            title: const Text('سعر × كمية'),
            onChanged: (v) => setState(() => _billingMode = v ?? 'perUnit'),
          ),
          if (_billingMode == 'perUnit') _tf(_unit, 'اسم الوحدة (مثل: أمبير)'),
          SwitchListTile(
            value: _pricingFixed,
            title: const Text('أسعار الفئات ثابتة؟'),
            onChanged: (v) => setState(() => _pricingFixed = v),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48)),
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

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
