import 'package:flutter/material.dart';
import '../models/app_config.dart';
import '../models/subscriber.dart';
import '../services/config_service.dart';
import '../services/database_helper.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class SubscriberFormScreen extends StatefulWidget {
  final Subscriber? subscriber;
  const SubscriberFormScreen({super.key, this.subscriber});
  @override
  State<SubscriberFormScreen> createState() => _SubscriberFormScreenState();
}

class _SubscriberFormScreenState extends State<SubscriberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late AppConfig cfg;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _price = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _received = TextEditingController();
  final _prevDebt = TextEditingController();
  final _notes = TextEditingController();
  final Map<String, TextEditingController> _custom = {};

  String? _category;
  String _expiry = '';

  bool get _isEdit => widget.subscriber != null;

  @override
  void initState() {
    super.initState();
    cfg = appConfig.value;
    final s = widget.subscriber;
    if (s != null) {
      _name.text = s.name;
      _phone.text = s.phone;
      _price.text = s.unitPrice == 0 ? '' : num0(s.unitPrice);
      _qty.text = num0(s.quantity);
      _received.text = s.amountReceived == 0 ? '' : num0(s.amountReceived);
      _prevDebt.text = s.previousDebt == 0 ? '' : num0(s.previousDebt);
      _notes.text = s.notes;
      _category = s.category.isEmpty ? null : s.category;
      _expiry = s.expiryDate;
    }
    final names = cfg.categories.map((c) => c.name).toList();
    if (_category != null && !names.contains(_category)) _category = null;
    if (_category == null && names.isNotEmpty) _category = names.first;
    for (final f in cfg.customFields) {
      _custom[f.id] =
          TextEditingController(text: s?.customValues[f.id] ?? '');
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _price,
      _qty,
      _received,
      _prevDebt,
      _notes,
      ..._custom.values
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  Category? get _selectedCat {
    if (_category == null) return null;
    for (final c in cfg.categories) {
      if (c.name == _category) return c;
    }
    return null;
  }

  double get _unitPrice {
    if (cfg.pricingFixed && _selectedCat != null) return _selectedCat!.price;
    return _d(_price);
  }

  double get _quantity => cfg.billingMode == 'perUnit' ? _d(_qty) : 1;
  double get _amount => _unitPrice * _quantity;
  double get _remaining => _amount - _d(_received);
  double get _debt => _d(_prevDebt) + (_remaining > 0 ? _remaining : 0);

  Future<void> _pickDate(void Function(String) onPicked, String current) async {
    final now = DateTime.now();
    final initial =
        current.isNotEmpty ? (DateTime.tryParse(current) ?? now) : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      onPicked(
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final cv = <String, String>{};
    _custom.forEach((k, c) => cv[k] = c.text.trim());
    final s = Subscriber(
      id: widget.subscriber?.id,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      category: _category ?? '',
      unitPrice: _unitPrice,
      quantity: _quantity,
      amountReceived: _d(_received),
      previousDebt: _d(_prevDebt),
      expiryDate: _expiry,
      notes: _notes.text.trim(),
      customValues: cv,
    );
    if (s.id == null) {
      await DatabaseHelper.instance.insert(s);
    } else {
      await DatabaseHelper.instance.update(s);
    }
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final id = widget.subscriber?.id;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف المشترك'),
        content: const Text('هل أنت متأكد من الحذف؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.delete(id);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perUnit = cfg.billingMode == 'perUnit';
    final lockPrice = cfg.pricingFixed && _selectedCat != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'تعديل مشترك' : 'مشترك جديد'),
        actions: [
          if (_isEdit)
            IconButton(
                onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _tf(_name, 'اسم المشترك',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null),
            _tf(_phone, 'رقم الهاتف', type: TextInputType.phone),
            if (cfg.categories.isNotEmpty) _categoryField(),
            if (perUnit)
              _tf(_qty, 'عدد ${cfg.unitLabel}',
                  type: TextInputType.number, recalc: true),
            _priceField(perUnit, lockPrice),
            _tf(_received, 'المبلغ الواصل (${cfg.currency})',
                type: TextInputType.number, recalc: true),
            _tf(_prevDebt, 'ديون سابقة (${cfg.currency})',
                type: TextInputType.number, recalc: true),
            // الحقول المخصّصة
            ...cfg.customFields.map(_customField),
            _dateField('تاريخ الانتهاء', _expiry,
                (v) => setState(() => _expiry = v)),
            _tf(_notes, 'ملاحظات', maxLines: 2),
            const SizedBox(height: 10),
            _summary(),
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
      ),
    );
  }

  Widget _priceField(bool perUnit, bool lockPrice) {
    final label =
        perUnit ? 'سعر ${cfg.unitLabel} (${cfg.currency})' : 'المبلغ (${cfg.currency})';
    if (lockPrice) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InputDecorator(
          decoration: InputDecoration(
              labelText: '$label — من الفئة', filled: true),
          child: Text(money(_selectedCat!.price, cfg.currency)),
        ),
      );
    }
    return _tf(_price, label, type: TextInputType.number, recalc: true);
  }

  Widget _categoryField() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          value: _category,
          decoration: const InputDecoration(labelText: 'الفئة'),
          items: cfg.categories
              .map((c) =>
                  DropdownMenuItem(value: c.name, child: Text(c.name)))
              .toList(),
          onChanged: (v) => setState(() => _category = v),
        ),
      );

  Widget _customField(FieldDef f) {
    if (f.type == 'date') {
      return _dateField(f.label, _custom[f.id]!.text,
          (v) => setState(() => _custom[f.id]!.text = v));
    }
    return _tf(_custom[f.id]!, f.label,
        type:
            f.type == 'number' ? TextInputType.number : TextInputType.text);
  }

  Widget _summary() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kSeed.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kSeed.withOpacity(0.18)),
        ),
        child: Column(
          children: [
            _row('مبلغ الاشتراك', money(_amount, cfg.currency)),
            _row('المبلغ المتبقي', money(_remaining, cfg.currency)),
            _row('مجموع الديون', money(_debt, cfg.currency), bold: true),
          ],
        ),
      );

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
            Text(value,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                    color: bold ? kSeed : null)),
          ],
        ),
      );

  Widget _dateField(String label, String value, void Function(String) onPicked) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () => _pickDate(onPicked, value),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              filled: true,
              suffixIcon: const Icon(Icons.calendar_today, size: 18),
            ),
            child: Text(value.isEmpty ? 'اختر التاريخ' : value),
          ),
        ),
      );

  Widget _tf(TextEditingController c, String label,
          {TextInputType? type,
          bool recalc = false,
          int maxLines = 1,
          String? Function(String?)? validator}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          keyboardType: type,
          maxLines: maxLines,
          validator: validator,
          onChanged: recalc ? (_) => setState(() {}) : null,
          decoration: InputDecoration(labelText: label),
        ),
      );
}
