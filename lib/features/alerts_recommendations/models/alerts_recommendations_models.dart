import 'package:flutter/material.dart';

/// Alert Severity levels
enum AlertSeverity {
  high('مرتفع (حرِج)', Color(0xFFBA1A1A), Color(0xFFFFDAD6), Color(0xFF93000A)),
  medium('متوسط', Color(0xFF495167), Color(0xFFDCE9FF), Color(0xFF0B1C30)),
  low('منخفض', Color(0xFF6E7977), Color(0xFFE5EEFF), Color(0xFF3E4947)),
  info('معلوماتي', Color(0xFF006C49), Color(0xFFD4F8E8), Color(0xFF005236));

  final String label;
  final Color primaryColor;
  final Color containerColor;
  final Color onContainerColor;

  const AlertSeverity(
    this.label,
    this.primaryColor,
    this.containerColor,
    this.onContainerColor,
  );
}

/// Alert Category Types
enum AlertCategory {
  all('نوع التنبيه: جميع التنبيهات'),
  sales('المبيعات والإيرادات'),
  inventory('المخزون ونقاط الطلب'),
  products('المنتجات والكتالوج'),
  dataQuality('جودة وتوافق البيانات'),
  unusualPatterns('الأنماط غير المعتادة');

  final String label;
  const AlertCategory(this.label);
}

/// Alert Review Status
enum AlertStatus {
  all('الحالة: الكل'),
  newAlert('جديد (غير مقروء)'),
  reviewed('تمت المراجعة'),
  dismissed('تم التجاهل');

  final String label;
  const AlertStatus(this.label);
}

/// Evidence Comparison Table Row
class EvidenceComparisonRow {
  final String metricName;
  final String previousPeriod;
  final String currentPeriod;
  final String difference;
  final bool isNegative;

  const EvidenceComparisonRow({
    required this.metricName,
    required this.previousPeriod,
    required this.currentPeriod,
    required this.difference,
    this.isNegative = false,
  });
}

/// Evidence Details for an Alert
class AlertEvidence {
  final String whatSystemNoticed;
  final String whyTriggered;
  final List<EvidenceComparisonRow> tableRows;
  final String analyticalBounds;
  final String suggestedAction;
  final String? comparisonPeriod;

  const AlertEvidence({
    required this.whatSystemNoticed,
    required this.whyTriggered,
    required this.tableRows,
    required this.analyticalBounds,
    required this.suggestedAction,
    this.comparisonPeriod = 'فترة المقارنة: 30 يوماً',
  });
}

/// Priority Alert Item
class AlertItem {
  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;
  final AlertCategory category;
  final String categoryLabel;
  final String timeAgo;
  final String? badgeText;
  final IconData icon;
  final AlertEvidence? evidence;
  final String? sku;
  final String? productName;
  bool isReviewed;
  bool isDismissed;

  AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    required this.categoryLabel,
    required this.timeAgo,
    this.badgeText,
    required this.icon,
    this.evidence,
    this.sku,
    this.productName,
    this.isReviewed = false,
    this.isDismissed = false,
  });
}

/// AI Recommendation Item
class RecommendationItem {
  final String id;
  final String priorityLabel;
  final String impactLabel;
  final Color priorityBgColor;
  final Color priorityTextColor;
  final Color impactTextColor;
  final String title;
  final String context;
  final String? footerMetricLabel;
  final String? footerMetricValue;
  final Color? footerMetricColor;
  final String buttonLabel;
  final bool isPrimaryButton;

  const RecommendationItem({
    required this.id,
    required this.priorityLabel,
    required this.impactLabel,
    required this.priorityBgColor,
    required this.priorityTextColor,
    required this.impactTextColor,
    required this.title,
    required this.context,
    this.footerMetricLabel,
    this.footerMetricValue,
    this.footerMetricColor,
    required this.buttonLabel,
    this.isPrimaryButton = false,
  });
}

/// Historical Alert Record
class AlertHistoryRecord {
  final String date;
  final String title;
  final String type;
  final AlertSeverity severity;
  final String skuOrCategory;
  final String status;
  final String actionTaken;
  final IconData statusIcon;

  const AlertHistoryRecord({
    required this.date,
    required this.title,
    required this.type,
    required this.severity,
    required this.skuOrCategory,
    required this.status,
    required this.actionTaken,
    required this.statusIcon,
  });
}

/// Filter State
class AlertsFilterState {
  final String searchQuery;
  final AlertCategory selectedCategory;
  final AlertSeverity? selectedSeverity;
  final AlertStatus selectedStatus;
  final String selectedPeriod;

  const AlertsFilterState({
    this.searchQuery = '',
    this.selectedCategory = AlertCategory.all,
    this.selectedSeverity,
    this.selectedStatus = AlertStatus.all,
    this.selectedPeriod = 'آخر 30 يوماً',
  });

  AlertsFilterState copyWith({
    String? searchQuery,
    AlertCategory? selectedCategory,
    AlertSeverity? selectedSeverity,
    bool clearSeverity = false,
    AlertStatus? selectedStatus,
    String? selectedPeriod,
  }) {
    return AlertsFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSeverity: clearSeverity ? null : (selectedSeverity ?? this.selectedSeverity),
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
    );
  }
}

/// Repository of initial sample data matching the exact template provided
class AlertsMockData {
  AlertsMockData._();

  static List<AlertItem> getInitialAlerts() {
    return [
      AlertItem(
        id: 'ALERT-001',
        title: 'انخفاض ملحوظ في مبيعات كريم الترطيب الليلي (SKU-7720)',
        description:
            'تراجع حجم الإيراد بنسبة -14.2% مقارنة بالفترة السابقة، حيث انخفض الإيراد من 137,800 ر.س إلى 118,200 ر.س بفارق نقدي قدره 19,600 ر.س.',
        severity: AlertSeverity.high,
        category: AlertCategory.sales,
        categoryLabel: 'مبيعات',
        timeAgo: 'منذ ساعتين',
        badgeText: 'جديد',
        icon: Icons.trending_down_rounded,
        sku: 'SKU-7720',
        productName: 'كريم الترطيب الليلي',
        evidence: const AlertEvidence(
          whatSystemNoticed:
              'تراجع مستمر في حجم المبيعات الإجمالية بمقدار 19,600 ر.س خلال فترة الرصد الأخيرة مقارنة بالشهر السابق، مع انحدار معدل الطلب الأسبوعي من 120 إلى 98 طلباً.',
          whyTriggered:
              'تجاوز معدل الانخفاض حاجز الحساسية الإحصائي المحدد في إعدادات المنظومة وهو (-10.0%)، حيث سجل الانخفاض الفعلي -14.2% على مدار 30 يوماً متواصلة.',
          comparisonPeriod: 'فترة المقارنة: 30 يوماً',
          tableRows: [
            EvidenceComparisonRow(
              metricName: 'إجمالي الإيراد النقدي',
              previousPeriod: '137,800 ر.س',
              currentPeriod: '118,200 ر.س',
              difference: '-19,600 ر.س (-14.2%)',
              isNegative: true,
            ),
            EvidenceComparisonRow(
              metricName: 'الكميات المباعة',
              previousPeriod: '2,540 علبة',
              currentPeriod: '2,180 علبة',
              difference: '-360 علبة (-14.1%)',
              isNegative: true,
            ),
            EvidenceComparisonRow(
              metricName: 'متوسط قيمة الطلب الفردي',
              previousPeriod: '114.8 ر.س',
              currentPeriod: '112.5 ر.س',
              difference: '-2.3 ر.س (-2.0%)',
              isNegative: true,
            ),
          ],
          analyticalBounds:
              'يوثق النظام حقيقة الانخفاض العددي بالسجلات دون الجزم بالسبب الخارجي (مثل انطلاق حملة تسويقية لمنافس جديد، أو تأثر الطلب بتغير نمط التسوق الموسمي).',
          suggestedAction:
              'مراجعة تسعير الصنف وإطلاق حزمة ترويجية مشتركة مع "سيروم الهيالورونيك" مع إعادة فحص معدلات التحويل بعد 7 أيام.',
        ),
      ),
      AlertItem(
        id: 'ALERT-002',
        title: 'منتجات بلغت رصيد الصفر وتحت حد إعادة الطلب',
        description:
            'تم رصد 6 أصناف برصيد مسجل = 0، وأبرزها "وسائد قطنية مريحة (HOM-1090)" بعجز قدره 155 وحدة عن حد الطلب الأدنى، مما يهدد بتعطل تلبية الطلبات الواردة.',
        severity: AlertSeverity.high,
        category: AlertCategory.inventory,
        categoryLabel: 'مخزون',
        timeAgo: 'اليوم • 09:15 ص',
        badgeText: 'يتطلب توريد',
        icon: Icons.remove_shopping_cart_rounded,
        sku: 'HOM-1090',
        productName: 'وسائد قطنية مريحة',
      ),
      AlertItem(
        id: 'ALERT-003',
        title: 'اختلاف محتمل في توافق حركة ورصيد المخزون',
        description:
            'الصنف "سماعات لاسلكية برو (SKU-8921)": الرصيد المسجل في ملف المخزون يبلغ 540 وحدة بينما رصيد الحركة التراكمي المحسوب يسجل 585 وحدة بفارق 45 وحدة تحتاج لتسوية مستندية.',
        severity: AlertSeverity.medium,
        category: AlertCategory.dataQuality,
        categoryLabel: 'جودة البيانات',
        timeAgo: 'أمس',
        badgeText: 'تدقيق القيود',
        icon: Icons.rule_rounded,
        sku: 'SKU-8921',
        productName: 'سماعات لاسلكية برو',
      ),
      AlertItem(
        id: 'ALERT-004',
        title: 'تركز 62.5% من الإيرادات في أعلى 15% من المنتجات',
        description:
            'يُظهر تحليل باريتو اعتمادية مالية على 28 صنفاً رئيسياً من أصل 184 منتجاً نشطاً. أي تعثر في سلاسل توريد هذه الأصناف سيؤثر مباشرة على إجمالي السيولة والربحية الشهرية.',
        severity: AlertSeverity.info,
        category: AlertCategory.sales,
        categoryLabel: 'أداء عام',
        timeAgo: '28 يونيو',
        badgeText: 'استراتيجي',
        icon: Icons.pie_chart_outline_rounded,
      ),
    ];
  }

  static List<RecommendationItem> getRecommendations() {
    return const [
      RecommendationItem(
        id: 'REC-001',
        priorityLabel: 'أولوية قصوى • حزم ترويجية',
        impactLabel: 'تأثير مباشر',
        priorityBgColor: Color(0xFFCCFBF1),
        priorityTextColor: Color(0xFF0F766E),
        impactTextColor: Color(0xFF006C49),
        title: 'تفعيل حزمة مبيعات ترويجية (Bundle) لكريم الترطيب مع سيروم الهيالورونيك',
        context:
            'استناداً إلى تراجع كريم الترطيب بنسبة 14.2% مع وجود إقبال مرتفع على سيروم الهيالورونيك، حيث أظهر تحليل السلال أن 38% من المشترين يفضلون جمعهما معاً.',
        footerMetricLabel: 'الأثر المتوقع',
        footerMetricValue: 'رفع متوسط قيمة السلة وتصريف المخزون',
        footerMetricColor: Color(0xFF006C49),
        buttonLabel: 'استكشاف تفاصيل الحزمة',
        isPrimaryButton: true,
      ),
      RecommendationItem(
        id: 'REC-002',
        priorityLabel: 'أولوية مرتفعة • إمداد وتوريد',
        impactLabel: 'عاجل جداً',
        priorityBgColor: Color(0xFFFFDAD6),
        priorityTextColor: Color(0xFFBA1A1A),
        impactTextColor: Color(0xFFBA1A1A),
        title: 'إصدار أمر شراء عاجل لـ 3 أصناف حرجة بالمخزون',
        context:
            'وسائد قطنية مريحة، ساعة ذكية ألترا، وجهاز تنقية الهواء؛ الأرصدة المتوفرة بالمستودع تكفي لأقل من 8 أيام عمل وفق معدل السحب اليومي.',
        footerMetricLabel: 'الكمية المقترحة',
        footerMetricValue: '620 وحدة مجتمعة',
        footerMetricColor: Color(0xFF0B1C30),
        buttonLabel: 'إعداد مسودة التوريد',
      ),
      RecommendationItem(
        id: 'REC-003',
        priorityLabel: 'أولوية متوسطة • تدقيق هوامش',
        impactLabel: 'بيانات مالية',
        priorityBgColor: Color(0xFFDCE9FF),
        priorityTextColor: Color(0xFF0B1C30),
        impactTextColor: Color(0xFF495167),
        title: 'مراجعة تكاليف 12 منتجاً لاستكمال حساب الهامش الربحي بدقة',
        context:
            '12 صنفاً في فئة العناية الشخصية تفتقر لبيانات تكلفة الشراء المحدثة في ملف sales_data.xlsx، مما يعطل تقارير الربحية الدقيقة.',
        footerMetricLabel: '',
        footerMetricValue: '12 صنفاً متبقياً',
        footerMetricColor: Color(0xFF64748B),
        buttonLabel: 'تحديث سجل التكاليف',
      ),
      RecommendationItem(
        id: 'REC-004',
        priorityLabel: 'استراتيجية • تخطيط مالي',
        impactLabel: 'توزيع سيولة',
        priorityBgColor: Color(0xFFD4F8E8),
        priorityTextColor: Color(0xFF00714D),
        impactTextColor: Color(0xFF006C49),
        title: 'تنويع استثمارات المخزون وتخفيف تركز رأس المال في الإلكترونيات',
        context:
            'أكثر من 54% من رأس مال المخزون مجمد حالياً في أجهزة إلكترونية بطيئة الحركة نسبياً (متوسط مكوث المخزون يفوق 68 يوماً).',
        footerMetricLabel: '',
        footerMetricValue: '+18% كفاءة سيولة',
        footerMetricColor: Color(0xFF006C49),
        buttonLabel: 'عرض خطة التوازن المقترحة',
      ),
    ];
  }

  static List<AlertHistoryRecord> getHistoryRecords() {
    return const [
      AlertHistoryRecord(
        date: '28 يونيو 2024',
        title: 'نفاد مخزون وشيك لزيت الأرجان النقي',
        type: 'مخزون',
        severity: AlertSeverity.high,
        skuOrCategory: 'SKU-4410 (عناية)',
        status: 'تمت المعالجة',
        actionTaken: 'تم إصدار أمر شراء برقم PO-9921',
        statusIcon: Icons.done_all_rounded,
      ),
      AlertHistoryRecord(
        date: '25 يونيو 2024',
        title: 'قفزة غير اعتيادية في مبيعات الشواحن السريعة',
        type: 'مبيعات',
        severity: AlertSeverity.medium,
        skuOrCategory: 'SKU-3120 (إلكترونيات)',
        status: 'تمت المراجعة',
        actionTaken: 'تأكيد نجاح الحملة الإعلانية المؤقتة',
        statusIcon: Icons.check_rounded,
      ),
      AlertHistoryRecord(
        date: '22 يونيو 2024',
        title: 'عدم تطابق في باركود منتج القهوة المختصة',
        type: 'جودة بيانات',
        severity: AlertSeverity.low,
        skuOrCategory: 'SKU-1088 (أغذية)',
        status: 'تمت المعالجة',
        actionTaken: 'تحديث رمز UPC في قاعدة البيانات',
        statusIcon: Icons.done_all_rounded,
      ),
      AlertHistoryRecord(
        date: '18 يونيو 2024',
        title: 'ركود صنف حقائب السفر الكلاسيكية لأكثر من 90 يوماً',
        type: 'مخزون ركود',
        severity: AlertSeverity.medium,
        skuOrCategory: 'SKU-6512 (أمتعة)',
        status: 'قيد المتابعة',
        actionTaken: 'إدراج الصنف في تخفيضات نهاية الموسم',
        statusIcon: Icons.pending_outlined,
      ),
      AlertHistoryRecord(
        date: '14 يونيو 2024',
        title: 'تكرار تسجيل عميل وهمي بأرقام معاملات متطابقة',
        type: 'أنماط غير معتادة',
        severity: AlertSeverity.high,
        skuOrCategory: 'بوابة الدفع',
        status: 'تمت المعالجة',
        actionTaken: 'حظر الحساب وتنظيف 4 قيود مكررة',
        statusIcon: Icons.done_all_rounded,
      ),
    ];
  }
}
