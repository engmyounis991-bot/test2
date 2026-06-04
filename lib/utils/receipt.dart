import 'package:url_launcher/url_launcher.dart';
import '../models/app_config.dart';
import '../models/subscriber.dart';
import 'formatters.dart';

String buildReceipt(AppConfig cfg, Subscriber s) {
  final c = cfg.currency;
  final b = StringBuffer();
  b.writeln('🧾 ${cfg.businessName.isEmpty ? 'وصل اشتراك' : cfg.businessName}');
  b.writeln('━━━━━━━━━━━━━');
  b.writeln('المشترك: ${s.name}');
  if (s.category.isNotEmpty) b.writeln('الفئة: ${s.category}');
  if (cfg.billingMode == 'perUnit') {
    b.writeln('عدد ${cfg.unitLabel}: ${num0(s.quantity)}');
    b.writeln('سعر ${cfg.unitLabel}: ${money(s.unitPrice, c)}');
  }
  b.writeln('مبلغ الاشتراك: ${money(s.amount, c)}');
  b.writeln('الواصل: ${money(s.amountReceived, c)}');
  b.writeln('المتبقي: ${money(s.remaining, c)}');
  b.writeln('مجموع الديون: ${money(s.totalDebt, c)}');
  if (s.expiryDate.isNotEmpty) b.writeln('تاريخ الانتهاء: ${s.expiryDate}');
  // الحقول المخصّصة المؤشّرة "تظهر بالوصل"
  for (final f in cfg.customFields) {
    if (!f.showOnReceipt) continue;
    final val = s.customValues[f.id];
    if (val != null && val.trim().isNotEmpty) {
      b.writeln('${f.label}: $val');
    }
  }
  if (s.notes.isNotEmpty) b.writeln('ملاحظات: ${s.notes}');
  b.writeln('━━━━━━━━━━━━━');
  if (cfg.receiptFooter.trim().isNotEmpty) b.writeln(cfg.receiptFooter.trim());
  if (cfg.ownerName.trim().isNotEmpty) b.writeln(cfg.ownerName.trim());
  if (cfg.phone.trim().isNotEmpty) b.writeln('📞 ${cfg.phone.trim()}');
  return b.toString();
}

Future<bool> sendWhatsApp(AppConfig cfg, Subscriber s) async {
  final phone = normalizePhone(s.phone);
  final text = Uri.encodeComponent(buildReceipt(cfg, s));
  final uri = Uri.parse('https://wa.me/$phone?text=$text');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
