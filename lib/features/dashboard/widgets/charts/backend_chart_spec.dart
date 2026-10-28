/// A validated chart specification selected by Django.
class BackendChartSpec {
  final String id;
  final String title;
  final String chartType;
  final List<String> labels;
  final List<double> values;
  final String valueLabel;
  final String unit;
  final String description;
  final List<double>? xValues;
  final List<Map<String, dynamic>> series;

  const BackendChartSpec({
    required this.id,
    required this.title,
    required this.chartType,
    required this.labels,
    required this.values,
    required this.valueLabel,
    required this.unit,
    required this.description,
    this.xValues,
    this.series = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'chart_type': chartType,
        'labels': labels,
        'values': values,
        'value_label': valueLabel,
        'unit': unit,
        'description': description,
        if (xValues != null) 'x_values': xValues,
        if (series.isNotEmpty) 'series': series,
      };

  factory BackendChartSpec.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['labels'];
    final rawValues = json['values'];
    if (rawLabels is! List || rawValues is! List || rawLabels.length < 2 || rawLabels.length != rawValues.length) {
      throw const FormatException('بيانات الرسم غير مكتملة أو غير متطابقة.');
    }
    final labels = rawLabels.map((e) => e.toString()).toList(growable: false);
    final values = <double>[];
    for (final value in rawValues) {
      if (value is! num || !value.toDouble().isFinite) {
        throw const FormatException('يحتوي الرسم على قيمة رقمية غير صالحة.');
      }
      values.add(value.toDouble());
    }
    final type = (json['chart_type'] ?? '').toString();
    const supported = {
      'line', 'area', 'combo', 'vertical_bar', 'horizontal_bar', 'grouped_bar',
      'stacked_bar', 'stacked_100', 'donut', 'pie', 'waterfall',
      'histogram', 'pareto', 'bullet', 'bar',
    };
    if (!supported.contains(type)) {
      throw FormatException('نوع الرسم غير مدعوم: $type');
    }
    if ((type == 'pie' || type == 'donut') && (values.any((v) => v < 0) || values.where((v) => v > 0).length < 2)) {
      throw const FormatException('لا تصلح القيم لإنشاء رسم دائري.');
    }
    final rawX = json['x_values'];
    List<double>? xValues;
    if (rawX is List && rawX.length == values.length && rawX.every((v) => v is num && v.toDouble().isFinite)) {
      xValues = rawX.map((v) => (v as num).toDouble()).toList(growable: false);
    }
    final rawSeries = json['series'];
    final series = rawSeries is List
        ? rawSeries.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(growable: false)
        : const <Map<String, dynamic>>[];
    for (final item in series) {
      final seriesValues = item['values'];
      if (seriesValues is! List || seriesValues.length != labels.length ||
          !seriesValues.every((v) => v is num && v.toDouble().isFinite)) {
        throw const FormatException('إحدى سلاسل الرسم لا تتطابق مع التسميات أو تحتوي قيمة غير صالحة.');
      }
    }
    if ({'combo', 'grouped_bar', 'stacked_bar', 'stacked_100'}.contains(type) && series.length < 2) {
      throw const FormatException('هذا النوع من الرسوم يحتاج سلسلتين من البيانات على الأقل.');
    }
    if ({'vertical_bar', 'horizontal_bar', 'bar', 'donut', 'pie'}.contains(type) && values.any((v) => v < 0)) {
      throw const FormatException('هذا النوع من الرسوم لا يمكنه عرض قيم سالبة بأمان.');
    }
    if ({'grouped_bar', 'stacked_bar', 'stacked_100', 'combo'}.contains(type) &&
        series.any((item) => (item['values'] as List).any((v) => (v as num).toDouble() < 0))) {
      throw const FormatException('سلاسل الرسم تحتوي قيمًا سالبة لا يناسبها هذا النوع من العرض.');
    }
    if (type == 'waterfall') {
      if (values.length != 3 || values.any((value) => value < 0) || values[0] <= 0 || values[0] < values[1]) {
        throw const FormatException('مخطط الشلال يحتاج إلى المبيعات والتكلفة والربح بقيم غير سالبة.');
      }
      final tolerance = (values[0].abs() * 1e-6).clamp(0.01, double.infinity).toDouble();
      if ((values[0] - values[1] - values[2]).abs() > tolerance) {
        throw const FormatException('لا يمكن عرض مخطط الشلال لأن المبيعات ناقص التكلفة لا يساوي الربح.');
      }
    }
    if (type == 'bullet' && (values.length < 2 || values[0] < 0 || values[1] <= 0)) {
      throw const FormatException('مخطط الهدف يحتاج قيمة هدف موجبة وصالحة.');
    }
    return BackendChartSpec(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'تحليل بيانات').toString(),
      chartType: type,
      labels: labels,
      values: values,
      valueLabel: (json['value_label'] ?? '').toString(),
      unit: (json['unit'] ?? 'number').toString(),
      description: (json['description'] ?? '').toString(),
      xValues: xValues,
      series: series,
    );
  }
}

class BackendDashboardData {
  final int schemaVersion;
  final Map<String, dynamic> dataset;
  final List<Map<String, dynamic>> metrics;
  final List<BackendChartSpec> charts;
  final List<Map<String, dynamic>> sections;
  final String emptyMessage;

  const BackendDashboardData({
    required this.schemaVersion,
    required this.dataset,
    required this.metrics,
    required this.charts,
    required this.sections,
    required this.emptyMessage,
  });

  factory BackendDashboardData.fromJson(Map<String, dynamic> json) {
    final rawMetrics = json['metrics'];
    final rawCharts = json['charts'];
    final rawSections = json['sections'];
    final charts = <BackendChartSpec>[];
    if (rawCharts is List) {
      for (final item in rawCharts) {
        if (item is Map) {
          try {
            charts.add(BackendChartSpec.fromJson(Map<String, dynamic>.from(item)));
          } on FormatException {
            // Ignore only the invalid chart; keep the other valid dashboard content.
          }
        }
      }
    }
    return BackendDashboardData(
      schemaVersion: (json['schema_version'] as num?)?.toInt() ?? 1,
      dataset: json['dataset'] is Map ? Map<String, dynamic>.from(json['dataset'] as Map) : const {},
      metrics: rawMetrics is List ? rawMetrics.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
      charts: charts,
      sections: rawSections is List ? rawSections.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
      emptyMessage: (json['empty_message'] ?? '').toString(),
    );
  }

  Map<String, dynamic>? metric(String key) {
    for (final item in metrics) {
      if (item['key']?.toString() == key) return item;
    }
    return null;
  }

  Map<String, dynamic>? section(String id) {
    for (final item in sections) {
      if (item['id']?.toString() == id) return item;
    }
    return null;
  }

  BackendChartSpec? chart(String id) {
    for (final item in charts) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<Map<String, dynamic>> sectionItems(String id) {
    final raw = section(id)?['items'];
    if (raw is! List) return const <Map<String, dynamic>>[];
    return raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList(growable: false);
  }

  num? metricValue(String key) => metric(key)?['value'] is num ? metric(key)!['value'] as num : null;

  int? datasetInt(String key) {
    final value = dataset[key];
    return value is num ? value.toInt() : null;
  }
}
