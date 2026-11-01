import 'package:flutter/material.dart';

enum AlertSeverity {
  high('مرتفع', Color(0xFFBA1A1A), Color(0xFFFFDAD6), Color(0xFF93000A)),
  medium('متوسط', Color(0xFF8A5200), Color(0xFFFFF1D6), Color(0xFF704000)),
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

enum AlertCategory {
  all('جميع الأنواع'),
  sales('المبيعات'),
  inventory('المخزون'),
  dataQuality('جودة البيانات والمطابقة');

  final String label;
  const AlertCategory(this.label);
}

enum AlertStatus {
  all('كل الحالات'),
  newAlert('لم تتم المراجعة'),
  reviewed('تمت المراجعة'),
  dismissed('تم التجاهل');

  final String label;
  const AlertStatus(this.label);
}

class EvidenceDetailRow {
  final String label;
  final String value;

  const EvidenceDetailRow({required this.label, required this.value});
}

class AlertEvidence {
  final String whatSystemNoticed;
  final String whyTriggered;
  final List<EvidenceDetailRow> details;
  final String analyticalBounds;
  final String suggestedAction;

  const AlertEvidence({
    required this.whatSystemNoticed,
    required this.whyTriggered,
    required this.details,
    required this.analyticalBounds,
    required this.suggestedAction,
  });
}

class AlertItem {
  final String id;
  final String type;
  final String title;
  final String description;
  final AlertSeverity severity;
  final AlertCategory category;
  final String categoryLabel;
  final IconData icon;
  final int affectedCount;
  final List<String> affectedProducts;
  final AlertEvidence evidence;
  bool isReviewed;
  bool isDismissed;

  String get affectedCountLabel {
    switch (type) {
      case 'stock_consistency':
        return 'اختلافًا مرصودًا';
      case 'data_quality':
        return 'نوع ملاحظة';
      default:
        return 'منتجات';
    }
  }

  AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    required this.categoryLabel,
    required this.icon,
    required this.affectedCount,
    required this.affectedProducts,
    required this.evidence,
    this.isReviewed = false,
    this.isDismissed = false,
  });
}

class RecommendationItem {
  final String id;
  final String priorityLabel;
  final Color priorityBgColor;
  final Color priorityTextColor;
  final String title;
  final String message;
  final String basisLabel;
  final List<EvidenceDetailRow> evidence;

  const RecommendationItem({
    required this.id,
    required this.priorityLabel,
    required this.priorityBgColor,
    required this.priorityTextColor,
    required this.title,
    required this.message,
    required this.basisLabel,
    required this.evidence,
  });
}

class UnavailableCheck {
  final String name;
  final String reason;

  const UnavailableCheck({required this.name, required this.reason});
}

class AlertsFilterState {
  final String searchQuery;
  final AlertCategory selectedCategory;
  final AlertSeverity? selectedSeverity;
  final AlertStatus selectedStatus;

  const AlertsFilterState({
    this.searchQuery = '',
    this.selectedCategory = AlertCategory.all,
    this.selectedSeverity,
    this.selectedStatus = AlertStatus.all,
  });

  AlertsFilterState copyWith({
    String? searchQuery,
    AlertCategory? selectedCategory,
    AlertSeverity? selectedSeverity,
    bool clearSeverity = false,
    AlertStatus? selectedStatus,
  }) {
    return AlertsFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSeverity:
          clearSeverity ? null : (selectedSeverity ?? this.selectedSeverity),
      selectedStatus: selectedStatus ?? this.selectedStatus,
    );
  }
}

/// Converts the existing Django analysis response into presentation models.
/// This layer does not calculate business metrics; it only formats values that
/// Django/Pandas has already calculated.
class AlertsDashboardData {
  final List<AlertItem> alerts;
  final List<RecommendationItem> recommendations;
  final List<UnavailableCheck> unavailableChecks;
  final int dataQualityFindingTypes;
  final int impactedProductsCount;
  final bool hasConsistencyChecksInfo;
  final String qualityInterpretation;
  final List<String> notes;

  const AlertsDashboardData({
    required this.alerts,
    required this.recommendations,
    required this.unavailableChecks,
    required this.dataQualityFindingTypes,
    required this.impactedProductsCount,
    required this.hasConsistencyChecksInfo,
    required this.qualityInterpretation,
    required this.notes,
  });

  factory AlertsDashboardData.fromAnalysis(Map<String, dynamic>? analysis) {
    final root = _asMap(analysis);
    final anomaly = _asMap(root['anomaly_detection']);
    final stock = _asMap(root['stock_analysis']);
    final salesTrend = _asMap(root['sales_trend']);
    final quality = _asMap(root['data_quality']);
    final recommendationReport = _asMap(root['recommendations']);

    final rawAlerts = _asMapList(anomaly['alerts']);
    final alerts = <AlertItem>[];
    for (var index = 0; index < rawAlerts.length; index++) {
      final raw = rawAlerts[index];
      final type = _string(raw['type'], 'general');
      final affectedProducts = _stringList(raw['affected_products']);
      final evidence = _buildAlertEvidence(
        type: type,
        alert: raw,
        stock: stock,
        salesTrend: salesTrend,
        quality: quality,
      );
      final affectedCount = type == 'data_quality'
          ? _intValue(
              raw['issue_types_count'],
              fallback: _intValue(raw['affected_count']),
            )
          : _intValue(
              raw['affected_count'],
              fallback: affectedProducts.length,
            );

      alerts.add(
        AlertItem(
          id: '${type}_$index',
          type: type,
          title: type == 'sales_trend'
              ? _alertTitle(type)
              : _string(raw['title'], _alertTitle(type)),
          description: _string(raw['message'], 'اكتشف التحليل ملاحظة تستحق المراجعة.'),
          severity: _severityFromBackend(raw['severity']),
          category: _categoryFromType(type),
          categoryLabel: _categoryLabel(_categoryFromType(type)),
          icon: _iconForType(type),
          affectedCount: affectedCount,
          affectedProducts: affectedProducts,
          evidence: evidence,
        ),
      );
    }

    final rawRecommendations = _asMapList(recommendationReport['items']);
    final recommendations = <RecommendationItem>[];
    for (var index = 0; index < rawRecommendations.length; index++) {
      final raw = rawRecommendations[index];
      final priority = _string(raw['priority'], 'medium').toLowerCase();
      final colors = _priorityColors(priority);
      recommendations.add(
        RecommendationItem(
          id: _string(raw['type'], 'recommendation') + '_$index',
          priorityLabel: _priorityLabel(priority),
          priorityBgColor: colors.$1,
          priorityTextColor: colors.$2,
          title: _string(raw['title'], 'توصية من نتائج التحليل'),
          message: _string(raw['message'], 'لا يتوفر شرح إضافي لهذه التوصية.'),
          basisLabel: _basisLabel(raw['basis']),
          evidence: _buildRecommendationEvidence(raw),
        ),
      );
    }

    final unavailableChecks = _buildUnavailableChecks(quality);
    final findingCount = _intValue(
      quality['total_finding_types_count'],
      fallback: _intValue(quality['issue_types_count']),
    );

    // Count unique products using IDs where available, then resolve names from
    // alerts against the complete latest-stock product list. This avoids
    // counting the same product twice across multiple alert types.
    final impactedProductKeys = <String>{};
    final productNameToKey = <String, String>{};
    for (final product in _asMapList(stock['products'])) {
      final name = _string(product['product']);
      final id = _string(product['product_id']);
      final key = id.isNotEmpty
          ? 'id:$id'
          : (name.isNotEmpty ? 'name:$name' : '');
      if (key.isNotEmpty && name.isNotEmpty) productNameToKey[name] = key;
    }
    for (final stockKey in [
      'out_of_stock_products',
      'low_stock_products',
      'negative_stock_products',
      'unknown_stock_products',
    ]) {
      for (final product in _asMapList(stock[stockKey])) {
        final name = _string(product['product']);
        final id = _string(product['product_id']);
        final key = id.isNotEmpty
            ? 'id:$id'
            : (productNameToKey[name] ?? (name.isNotEmpty ? 'name:$name' : ''));
        if (key.isNotEmpty) impactedProductKeys.add(key);
      }
    }
    for (final alert in alerts) {
      for (final name in alert.affectedProducts) {
        final key = productNameToKey[name] ?? 'name:$name';
        if (name.trim().isNotEmpty) impactedProductKeys.add(key);
      }
    }

    return AlertsDashboardData(
      alerts: alerts,
      recommendations: recommendations,
      unavailableChecks: unavailableChecks,
      dataQualityFindingTypes: findingCount,
      impactedProductsCount: impactedProductKeys.length,
      hasConsistencyChecksInfo: quality.containsKey('unavailable_consistency_checks') ||
          quality.containsKey('consistency_checks'),
      qualityInterpretation: _string(
        quality['quality_interpretation'],
        'لا تتوفر خلاصة جودة بيانات في استجابة التحليل الحالية.',
      ),
      notes: _stringList(root['notes']),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _asMapList(Object? value) {
  if (value is! List) return <Map<String, dynamic>>[];
  return value.whereType<Map>().map(_asMap).toList(growable: false);
}

List<String> _stringList(Object? value) {
  if (value is! List) return <String>[];
  return value
      .where((item) => item != null && item.toString().trim().isNotEmpty)
      .map((item) => item.toString().trim())
      .toList(growable: false);
}

String _string(Object? value, [String fallback = '']) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

int _intValue(Object? value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double? _doubleValue(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

String _formatNumber(Object? value, {int decimals = 2}) {
  final number = _doubleValue(value);
  if (number == null || !number.isFinite) return 'غير متاح';
  final formatted = number == number.roundToDouble()
      ? number.toInt().toString()
      : number.toStringAsFixed(decimals);
  return formatted.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
}

String _formatPercentage(Object? value) {
  final number = _doubleValue(value);
  if (number == null || !number.isFinite) return 'غير متاح';
  final sign = number > 0 ? '+' : '';
  return '$sign${number.toStringAsFixed(1)}%';
}

AlertSeverity _severityFromBackend(Object? raw) {
  switch (_string(raw).toLowerCase()) {
    case 'high':
      return AlertSeverity.high;
    case 'info':
      return AlertSeverity.info;
    case 'low':
      return AlertSeverity.low;
    case 'warning':
    case 'medium':
    default:
      return AlertSeverity.medium;
  }
}

AlertCategory _categoryFromType(String type) {
  switch (type) {
    case 'stock':
    case 'low_stock':
    case 'negative_stock':
    case 'unknown_stock':
    case 'stock_consistency':
      return AlertCategory.inventory;
    case 'sales_trend':
      return AlertCategory.sales;
    case 'data_quality':
    default:
      return AlertCategory.dataQuality;
  }
}

String _categoryLabel(AlertCategory category) {
  switch (category) {
    case AlertCategory.sales:
      return 'المبيعات';
    case AlertCategory.inventory:
      return 'المخزون';
    case AlertCategory.dataQuality:
      return 'جودة البيانات';
    case AlertCategory.all:
      return 'عام';
  }
}

IconData _iconForType(String type) {
  switch (type) {
    case 'stock':
    case 'low_stock':
      return Icons.inventory_2_outlined;
    case 'negative_stock':
      return Icons.warning_amber_rounded;
    case 'unknown_stock':
      return Icons.help_outline_rounded;
    case 'stock_consistency':
      return Icons.sync_alt_rounded;
    case 'sales_trend':
      return Icons.trending_down_rounded;
    case 'data_quality':
      return Icons.fact_check_outlined;
    default:
      return Icons.notifications_active_outlined;
  }
}

String _alertTitle(String type) {
  switch (type) {
    case 'stock':
      return 'منتجات بآخر رصيد مسجل يساوي صفرًا';
    case 'low_stock':
      return 'منتجات برصيد منخفض';
    case 'negative_stock':
      return 'أرصدة مخزون سالبة';
    case 'unknown_stock':
      return 'تعذر تحديد أحدث رصيد لبعض المنتجات';
    case 'stock_consistency':
      return 'حركات مخزون تحتاج إلى المراجعة';
    case 'sales_trend':
      return 'تغير ملحوظ في اتجاه المبيعات';
    case 'data_quality':
      return 'ملاحظات على جودة البيانات';
    default:
      return 'ملاحظة من نتائج التحليل';
  }
}

AlertEvidence _buildAlertEvidence({
  required String type,
  required Map<String, dynamic> alert,
  required Map<String, dynamic> stock,
  required Map<String, dynamic> salesTrend,
  required Map<String, dynamic> quality,
}) {
  final details = <EvidenceDetailRow>[];
  var noticed = _string(alert['message'], 'اكتشف التحليل نتيجة تستحق المراجعة.');
  var why = 'ظهر هذا التنبيه لأن إحدى قواعد الفحص المطبقة على بيانات الملف تحققت.';
  var bounds = 'تعكس النتيجة البيانات المتاحة في الملف فقط، ولا تثبت وحدها سببًا تشغيليًا أو تجاريًا خارج هذه البيانات.';
  var action = 'راجع التفاصيل والسجلات المرتبطة قبل اتخاذ قرار تشغيلي.';

  if (type == 'stock' ||
      type == 'low_stock' ||
      type == 'negative_stock' ||
      type == 'unknown_stock') {
    final stockKey = switch (type) {
      'stock' => 'out_of_stock_products',
      'low_stock' => 'low_stock_products',
      'negative_stock' => 'negative_stock_products',
      _ => 'unknown_stock_products',
    };
    final products = _asMapList(stock[stockKey]);
    why = switch (type) {
      'stock' => 'يعرض النظام أحدث سجل لكل منتج، ثم يصنف الرصيد الصفري على أنه حالة تستحق التحقق.',
      'low_stock' => 'قورنت أحدث كمية مسجلة بحد إعادة الطلب المتوفر لذلك السجل أو بالحد الافتراضي عند غيابه.',
      'negative_stock' => 'توجد قيمة سالبة في أحدث رصيد صالح للمنتج.',
      _ => 'لم يعثر النظام على رصيد رقمي صالح في أحدث سجل للمنتج، ولم يستبدله برصيد أقدم.',
    };
    for (final product in products.take(12)) {
      final name = _string(product['product'], _string(product['product_id'], 'منتج غير مسمى'));
      final stockValue = product['stock_quantity'] == null
          ? 'غير متاح'
          : _formatNumber(product['stock_quantity']);
      final date = _string(product['date'], 'التاريخ غير متاح').split('T').first;
      final row = product['source_row_number'] == null
          ? ''
          : ' • الصف ${product['source_row_number']}';
      final id = _string(product['product_id']);
      details.add(
        EvidenceDetailRow(
          label: name,
          value: 'الرصيد: $stockValue${id.isEmpty ? '' : ' • الرمز: $id'} • التاريخ: $date$row',
        ),
      );
    }
    if (products.isEmpty) {
      details.add(const EvidenceDetailRow(
        label: 'تفاصيل المنتجات',
        value: 'لم تُرفق قائمة المنتجات المتأثرة في استجابة التحليل.',
      ));
    } else if (products.length > 12) {
      details.add(EvidenceDetailRow(
        label: 'منتجات إضافية',
        value: '${products.length - 12} منتجًا لم تُعرض تفاصيلها هنا.',
      ));
    }
    bounds = type == 'stock'
        ? 'الرصيد الصفري هو أحدث رصيد مسجل في الملف، وقد لا يمثل الرصيد الحالي إذا كانت هناك حركات أحدث غير مدرجة.'
        : type == 'low_stock'
            ? 'التصنيف لا يحسب أيام التغطية ولا يحدد كمية شراء مقترحة؛ يجب مراعاة سرعة البيع ومدة التوريد.'
            : type == 'negative_stock'
                ? 'قد تنتج القيم السالبة عن توقيت تسجيل الحركات أو تسويات غير موجودة في الملف؛ يلزم مراجعة المصدر.'
                : 'لا يمكن استنتاج الرصيد الحالي عندما تكون أحدث قيمة غير صالحة أو مفقودة.';
    action = 'راجع آخر سجل للمنتج وتأكد من المشتريات والمرتجعات والتسويات والحركات التي قد لا تكون مدرجة في الملف.';
  } else if (type == 'stock_consistency') {
    final check = _asMap(_asMap(quality['consistency_checks'])['stock_movement_review']);
    final examples = _asMapList(alert['examples']).isNotEmpty
        ? _asMapList(alert['examples'])
        : _asMapList(check['examples']);
    final compared = _intValue(check['compared_transitions']);
    final mismatches = _intValue(alert['affected_count'], fallback: _intValue(check['mismatch_rows']));
    details.add(EvidenceDetailRow(label: 'الانتقالات المقارنة', value: '$compared'));
    details.add(EvidenceDetailRow(label: 'الاختلافات المرصودة', value: '$mismatches'));
    if (check['mismatch_percentage'] != null) {
      details.add(EvidenceDetailRow(label: 'نسبة الاختلاف', value: '${_formatNumber(check['mismatch_percentage'], decimals: 1)}%'));
    }
    if (examples.isNotEmpty) {
      details.add(EvidenceDetailRow(
        label: 'الأمثلة المرفقة',
        value: '${examples.length > 8 ? 8 : examples.length} من ${mismatches} اختلافًا',
      ));
    }
    for (var index = 0; index < examples.length && index < 8; index++) {
      final example = examples[index];
      final product = _string(example['product'], 'منتج');
      details.add(EvidenceDetailRow(
        label: '$product • الصفوف ${example['previous_row_number'] ?? '?'} → ${example['current_row_number'] ?? '?'}',
        value: 'الرصيد السابق ${_formatNumber(example['previous_stock'])} − المبيع ${_formatNumber(example['quantity_sold_on_current_row'])} = متوقع ${_formatNumber(example['expected_stock_from_previous_balance_minus_current_sale'])} • المسجل ${_formatNumber(example['recorded_stock'])}',
      ));
    }
    why = 'يقارن الفحص الرصيد المسجل في السجل الحالي بالرصيد السابق ناقص الكمية المباعة في السجل الحالي.';
    bounds = 'الاختلاف لا يثبت وجود خطأ؛ قد تكون هناك مشتريات أو مرتجعات أو تسويات أو حركات أخرى غير ممثلة في الملف.';
    action = 'راجع أمثلة الصفوف وتسلسل حركات المنتج، ثم قارنها بمستندات الشراء والمرتجعات والتسويات.';
  } else if (type == 'sales_trend') {
    final coverage = _asMap(alert['coverage_review']);
    final firstAverage = alert['first_half_average'];
    final secondAverage = alert['second_half_average'];
    details.add(EvidenceDetailRow(label: 'متوسط مبيعات الفترات - النصف الأول', value: _formatNumber(firstAverage)));
    details.add(EvidenceDetailRow(label: 'متوسط مبيعات الفترات - النصف الثاني', value: _formatNumber(secondAverage)));
    final frequencyLabel = switch (_string(salesTrend['frequency'])) {
      'daily' => 'يومي',
      'weekly' => 'أسبوعي',
      'monthly' => 'شهري',
      _ => 'غير محدد',
    };
    details.add(EvidenceDetailRow(label: 'تجميع الفترات', value: frequencyLabel));
    details.add(EvidenceDetailRow(label: 'التغير في متوسط المبيعات', value: _formatPercentage(alert['change_percentage'])));
    details.add(EvidenceDetailRow(
      label: 'فترة النصف الأول',
      value: '${_string(alert['first_half_start'], 'غير متاح')} — ${_string(alert['first_half_end'], 'غير متاح')}',
    ));
    details.add(EvidenceDetailRow(
      label: 'فترة النصف الثاني',
      value: '${_string(alert['second_half_start'], 'غير متاح')} — ${_string(alert['second_half_end'], 'غير متاح')}',
    ));
    if (coverage.isNotEmpty) {
      if (coverage['first_half_average_rows'] != null) {
        details.add(EvidenceDetailRow(
          label: 'متوسط عدد السجلات - النصف الأول',
          value: _formatNumber(coverage['first_half_average_rows']),
        ));
      }
      if (coverage['second_half_average_rows'] != null) {
        details.add(EvidenceDetailRow(
          label: 'متوسط عدد السجلات - النصف الثاني',
          value: _formatNumber(coverage['second_half_average_rows']),
        ));
      }
      details.add(EvidenceDetailRow(
        label: 'تغير متوسط عدد السجلات',
        value: _formatPercentage(coverage['change_percentage']),
      ));
      if (coverage['sales_per_row_change_percentage'] != null) {
        details.add(EvidenceDetailRow(
          label: 'تغير متوسط المبيعات لكل سجل',
          value: _formatPercentage(coverage['sales_per_row_change_percentage']),
        ));
      }
    }
    why = 'قارن النظام متوسط مجاميع المبيعات في الفترات المتاحة بالنصف الأول مع متوسطها في النصف الثاني، وأظهر التنبيه عند انخفاض المتوسط بنسبة 30% أو أكثر.';
    bounds = _string(
      coverage['message'],
      'المقارنة تصف الفترات المتاحة في الملف ولا تحدد سبب تغير المبيعات. راجع اكتمال البيانات وتوزيع السجلات بين الفترتين.',
    );
    action = 'تحقق من اكتمال السجلات بين الفترتين، ثم راجع أداء المنتجات والفئات والأسعار وتوفر المخزون قبل تحديد سبب الانخفاض.';
  } else if (type == 'data_quality') {
    final issues = _asMap(quality['issues']);
    final issueLabels = <String, String>{
      'missing_cells': 'الخلايا الفارغة',
      'duplicate_rows': 'الصفوف المكررة',
      'invalid_date_rows': 'التواريخ غير الصالحة',
      'negative_numeric_values': 'القيم الرقمية السالبة',
      'invalid_numeric_values': 'القيم الرقمية غير الصالحة',
      'duplicate_column_names': 'أسماء الأعمدة المكررة',
      'sales_amount_mismatch_rows': 'اختلافات المبيعات عن الكمية × السعر',
      'cost_mismatch_rows': 'اختلافات التكلفة عن الكمية × تكلفة الوحدة',
      'conflicting_column_role_groups': 'تعارض تصنيف الأعمدة',
    };
    for (final entry in issueLabels.entries) {
      final count = _intValue(issues[entry.key]);
      if (count > 0) {
        details.add(EvidenceDetailRow(label: entry.value, value: '$count'));
      }
    }
    final checks = _asMap(quality['consistency_checks']);
    for (final key in ['sales_amount_vs_quantity_price', 'total_cost_vs_quantity_unit_cost']) {
      final check = _asMap(checks[key]);
      final examples = _asMapList(check['examples']);
      for (final example in examples.take(4)) {
        details.add(EvidenceDetailRow(
          label: 'الصف ${example['row_number'] ?? '?'}',
          value: 'المسجل ${_formatNumber(example['recorded_value'])} • المتوقع ${_formatNumber(example['expected_value'])} • الفرق ${_formatNumber(example['difference'])}',
        ));
      }
    }
    why = 'تظهر هذه النتيجة عند رصد قيم ناقصة أو مكررة أو غير صالحة، أو اختلافات في المقارنات الحسابية التي أمكن تنفيذها.';
    bounds = _string(quality['quality_interpretation'], bounds);
    action = 'افتح مصدر البيانات وراجع الصفوف المتأثرة قبل تصحيح أي قيمة؛ لا يمكن للنظام استنتاج القيمة الصحيحة من الاختلاف وحده.';
  }

  return AlertEvidence(
    whatSystemNoticed: noticed,
    whyTriggered: why,
    details: details,
    analyticalBounds: bounds,
    suggestedAction: action,
  );
}

List<EvidenceDetailRow> _buildRecommendationEvidence(Map<String, dynamic> item) {
  final evidence = _asMap(item['evidence']);
  final type = _string(item['type']);
  final rows = <EvidenceDetailRow>[];

  void add(String label, Object? value, {bool percentage = false}) {
    if (value == null) return;
    final formatted = percentage
        ? _formatPercentage(value)
        : value is num
            ? _formatNumber(value)
            : value.toString().trim();
    if (formatted.isNotEmpty && formatted != 'غير متاح') {
      rows.add(EvidenceDetailRow(label: label, value: formatted));
    }
  }

  switch (type) {
    case 'stock_replenishment':
    case 'low_stock_review':
      add('عدد المنتجات المعنية', evidence['affected_count']);
      final products = _stringList(evidence['products']);
      if (products.isNotEmpty) {
        rows.add(EvidenceDetailRow(label: 'أمثلة المنتجات', value: products.join('، ')));
      }
      add('حد إعادة الطلب العام عند غياب حد خاص', evidence['threshold']);
      break;
    case 'sales_decline_review':
      add('متوسط النصف الأول', evidence['first_half_average']);
      add('متوسط النصف الثاني', evidence['second_half_average']);
      add('التغير بين المتوسطين', evidence['change_percentage'], percentage: true);
      add('متوسط المبيعات لكل سجل - النصف الأول', evidence['first_half_average_sales_per_row']);
      add('متوسط المبيعات لكل سجل - النصف الثاني', evidence['second_half_average_sales_per_row']);
      add('التغير في متوسط المبيعات لكل سجل', evidence['sales_per_row_change_percentage'], percentage: true);
      break;
    case 'profitability_review':
      add('المنتج', evidence['product']);
      add('قيمة الربح', evidence['profit_amount']);
      add('قيمة المبيعات', evidence['sales_amount']);
      add('مصدر الربح', _profitSourceLabel(evidence['profit_source']));
      break;
    default:
      for (final entry in evidence.entries.take(5)) {
        if (entry.value is String || entry.value is num) {
          add(_recommendationEvidenceLabel(entry.key), entry.value);
        }
      }
  }
  return rows;
}

List<UnavailableCheck> _buildUnavailableChecks(Map<String, dynamic> quality) {
  final items = <UnavailableCheck>[];
  final rawItems = _asMapList(quality['unavailable_consistency_checks']);
  for (final item in rawItems) {
    final name = _string(item['name'], _checkName(item['check']));
    final reason = _string(item['reason'], 'لم تتوفر بيانات كافية لإجراء الفحص.');
    if (!items.any((existing) => existing.name == name)) {
      items.add(UnavailableCheck(name: name, reason: reason));
    }
  }

  if (items.isEmpty) {
    final checks = _asMap(quality['consistency_checks']);
    for (final entry in checks.entries) {
      final check = _asMap(entry.value);
      if (check['available'] == false) {
        final name = _checkName(entry.key);
        final reason = _string(check['reason'], 'لم تتوفر بيانات كافية لإجراء الفحص.');
        items.add(UnavailableCheck(name: name, reason: reason));
      }
    }
  }
  return items;
}

String _checkName(Object? key) {
  switch (_string(key)) {
    case 'sales_amount_vs_quantity_price':
      return 'فحص توافق المبيعات مع الكمية وسعر الوحدة';
    case 'total_cost_vs_quantity_unit_cost':
      return 'فحص توافق التكلفة مع الكمية وتكلفة الوحدة';
    case 'stock_movement_review':
      return 'فحص انتقالات أرصدة المخزون';
    default:
      return 'فحص اتساق البيانات';
  }
}

String _recommendationEvidenceLabel(String key) {
  switch (key) {
    case 'affected_count':
      return 'عدد العناصر المتأثرة';
    case 'change_percentage':
      return 'نسبة التغير';
    case 'first_half_average':
      return 'متوسط النصف الأول';
    case 'second_half_average':
      return 'متوسط النصف الثاني';
    default:
      return key;
  }
}

String _profitSourceLabel(Object? source) {
  switch (_string(source)) {
    case 'column':
      return 'قيمة ربح مسجلة في الملف';
    case 'estimated_gross_profit':
      return 'ربح إجمالي مقدّر من المبيعات والتكلفة';
    case 'column_with_nearest_date_fill':
    case 'column_with_nearest_date_fill_partial':
      return 'ربح مسجل مع استكمال جزئي بأقرب سجل مؤرخ';
    default:
      return _string(source, 'غير موضح');
  }
}

(Color, Color) _priorityColors(String priority) {
  switch (priority.toLowerCase()) {
    case 'high':
      return (const Color(0xFFFFDAD6), const Color(0xFFBA1A1A));
    case 'low':
      return (const Color(0xFFE5EEFF), const Color(0xFF495167));
    default:
      return (const Color(0xFFFFF1D6), const Color(0xFF704000));
  }
}

String _priorityLabel(String priority) {
  switch (priority.toLowerCase()) {
    case 'high':
      return 'أولوية مرتفعة';
    case 'low':
      return 'أولوية منخفضة';
    default:
      return 'أولوية متوسطة';
  }
}

String _basisLabel(Object? basis) {
  switch (_string(basis)) {
    case 'latest_recorded_stock':
      return 'أساس التوصية: أحدث رصيد مسجل لكل منتج';
    case 'latest_recorded_stock_and_reorder_threshold':
      return 'أساس التوصية: الرصيد المسجل وحد إعادة الطلب';
    case 'calculated_sales_trend':
      return 'أساس التوصية: مقارنة اتجاه المبيعات المحسوب';
    case 'complete_calculated_product_profit':
      return 'أساس التوصية: بيانات ربح متاحة للمنتج';
    case 'no_triggered_recommendation_rule':
      return 'أساس التوصية: لا توجد قاعدة توصية محددة تحققت';
    default:
      return 'أساس التوصية: قواعد التحليل المتاحة';
  }
}
