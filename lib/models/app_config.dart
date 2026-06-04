/// إعدادات التطبيق القابلة للتخصيص (نوع المشروع، الحقول، الفئات، المظهر).

class Category {
  String name;
  double price;
  Category({required this.name, this.price = 0});

  Map<String, dynamic> toJson() => {'name': name, 'price': price};
  factory Category.fromJson(Map<String, dynamic> m) =>
      Category(name: m['name'] ?? '', price: (m['price'] ?? 0).toDouble());
}

class FieldDef {
  String id;
  String label;
  String type; // text | number | date
  bool showOnReceipt;
  FieldDef({
    required this.id,
    required this.label,
    this.type = 'text',
    this.showOnReceipt = true,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'label': label, 'type': type, 'showOnReceipt': showOnReceipt};
  factory FieldDef.fromJson(Map<String, dynamic> m) => FieldDef(
        id: m['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        label: m['label'] ?? '',
        type: m['type'] ?? 'text',
        showOnReceipt: m['showOnReceipt'] ?? true,
      );
}

class AppConfig {
  String businessType; // generator | gym | internet | shop | other
  String businessName; // العنوان الرئيسي
  String ownerName; // يظهر بنهاية الوصل
  String phone;
  String location;
  String currency;
  String receiptFooter;
  bool pricingFixed; // هل أسعار الفئات ثابتة؟
  String billingMode; // flat (مبلغ ثابت) | perUnit (سعر × كمية)
  String unitLabel; // مثل "أمبير" لوضع perUnit
  List<Category> categories;
  List<FieldDef> customFields;
  String themeMode; // light | dark | system
  bool setupComplete;

  AppConfig({
    this.businessType = 'other',
    this.businessName = '',
    this.ownerName = '',
    this.phone = '',
    this.location = '',
    this.currency = 'د.ع',
    this.receiptFooter = '',
    this.pricingFixed = false,
    this.billingMode = 'flat',
    this.unitLabel = 'وحدة',
    List<Category>? categories,
    List<FieldDef>? customFields,
    this.themeMode = 'system',
    this.setupComplete = false,
  })  : categories = categories ?? [],
        customFields = customFields ?? [];

  factory AppConfig.initial() => AppConfig();

  Map<String, dynamic> toJson() => {
        'businessType': businessType,
        'businessName': businessName,
        'ownerName': ownerName,
        'phone': phone,
        'location': location,
        'currency': currency,
        'receiptFooter': receiptFooter,
        'pricingFixed': pricingFixed,
        'billingMode': billingMode,
        'unitLabel': unitLabel,
        'categories': categories.map((e) => e.toJson()).toList(),
        'customFields': customFields.map((e) => e.toJson()).toList(),
        'themeMode': themeMode,
        'setupComplete': setupComplete,
      };

  factory AppConfig.fromJson(Map<String, dynamic> m) => AppConfig(
        businessType: m['businessType'] ?? 'other',
        businessName: m['businessName'] ?? '',
        ownerName: m['ownerName'] ?? '',
        phone: m['phone'] ?? '',
        location: m['location'] ?? '',
        currency: m['currency'] ?? 'د.ع',
        receiptFooter: m['receiptFooter'] ?? '',
        pricingFixed: m['pricingFixed'] ?? false,
        billingMode: m['billingMode'] ?? 'flat',
        unitLabel: m['unitLabel'] ?? 'وحدة',
        categories: ((m['categories'] ?? []) as List)
            .map((e) => Category.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        customFields: ((m['customFields'] ?? []) as List)
            .map((e) => FieldDef.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        themeMode: m['themeMode'] ?? 'system',
        setupComplete: m['setupComplete'] ?? false,
      );

  AppConfig clone() => AppConfig.fromJson(toJson());

  /// قوالب جاهزة حسب نوع المشروع
  static AppConfig template(String type) {
    switch (type) {
      case 'generator':
        return AppConfig(
          businessType: 'generator',
          billingMode: 'perUnit',
          unitLabel: 'أمبير',
          pricingFixed: true,
          categories: [Category(name: 'عادي'), Category(name: 'ذهبي')],
          customFields: [
            FieldDef(id: 'cabinet', label: 'رقم الكابينة'),
            FieldDef(id: 'fuse', label: 'رقم الجوزة'),
          ],
        );
      case 'gym':
        return AppConfig(
          businessType: 'gym',
          billingMode: 'flat',
          pricingFixed: true,
          categories: [
            Category(name: 'شهري'),
            Category(name: 'ربع سنوي'),
            Category(name: 'سنوي'),
          ],
        );
      case 'internet':
        return AppConfig(
          businessType: 'internet',
          billingMode: 'flat',
          pricingFixed: true,
          categories: [Category(name: 'باقة أساسية'), Category(name: 'باقة مميزة')],
          customFields: [FieldDef(id: 'speed', label: 'السرعة')],
        );
      case 'shop':
        return AppConfig(businessType: 'shop', billingMode: 'flat');
      default:
        return AppConfig(businessType: 'other', billingMode: 'flat');
    }
  }
}
