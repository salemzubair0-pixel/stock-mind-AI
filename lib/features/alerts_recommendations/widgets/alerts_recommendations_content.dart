import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';
import 'alert_evidence_panel.dart';
import 'alert_priority_card.dart';
import 'alerts_filter_bar.dart';
import 'alerts_header_banner.dart';
import 'alerts_history_table.dart';
import 'alerts_summary_kpi_cards.dart';
import 'ai_analysis_logic_card.dart';
import 'recommendation_card.dart';

class AlertsRecommendationsContent extends StatefulWidget {
  final String fileName;
  final String analysisDate;
  final VoidCallback? onExportPdf;
  final VoidCallback? onExportExcel;
  final VoidCallback? onExportCsv;
  final ValueChanged<String>? onNavigateToProduct;

  const AlertsRecommendationsContent({
    super.key,
    this.fileName = 'sales_data.xlsx',
    this.analysisDate = '30 يونيو 2024 • 11:45 ص',
    this.onExportPdf,
    this.onExportExcel,
    this.onExportCsv,
    this.onNavigateToProduct,
  });

  @override
  State<AlertsRecommendationsContent> createState() =>
      _AlertsRecommendationsContentState();
}

class _AlertsRecommendationsContentState
    extends State<AlertsRecommendationsContent> {
  late List<AlertItem> _alerts;
  late List<RecommendationItem> _recommendations;
  late List<AlertHistoryRecord> _historyRecords;
  AlertsFilterState _filterState = const AlertsFilterState();
  String? _expandedEvidenceAlertId = 'ALERT-001'; // Default expanded for SKU-7720

  @override
  void initState() {
    super.initState();
    _alerts = AlertsMockData.getInitialAlerts();
    _recommendations = AlertsMockData.getRecommendations();
    _historyRecords = AlertsMockData.getHistoryRecords();
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: const Color(0xFF005C55),
        ),
      );
  }

  void _markReviewed(AlertItem alert) {
    setState(() {
      alert.isReviewed = true;
    });
    _showFeedback('تم وضع علامة تمت المراجعة على: "${alert.title}"');
  }

  void _dismissAlert(AlertItem alert) {
    setState(() {
      alert.isDismissed = true;
    });
    _showFeedback('تم تجاهل التنبيه: "${alert.title}"');
  }

  List<AlertItem> get _filteredAlerts {
    return _alerts.where((a) {
      if (a.isDismissed && _filterState.selectedStatus != AlertStatus.dismissed) {
        return false;
      }

      // Search query filter
      if (_filterState.searchQuery.isNotEmpty) {
        final query = _filterState.searchQuery.toLowerCase();
        final matchesTitle = a.title.toLowerCase().contains(query);
        final matchesDesc = a.description.toLowerCase().contains(query);
        final matchesSku = a.sku?.toLowerCase().contains(query) ?? false;
        final matchesProduct =
            a.productName?.toLowerCase().contains(query) ?? false;
        if (!matchesTitle && !matchesDesc && !matchesSku && !matchesProduct) {
          return false;
        }
      }

      // Category Filter
      if (_filterState.selectedCategory != AlertCategory.all &&
          a.category != _filterState.selectedCategory) {
        return false;
      }

      // Severity Filter
      if (_filterState.selectedSeverity != null &&
          a.severity != _filterState.selectedSeverity) {
        return false;
      }

      // Status Filter
      if (_filterState.selectedStatus == AlertStatus.newAlert &&
          (a.isReviewed || a.isDismissed)) {
        return false;
      } else if (_filterState.selectedStatus == AlertStatus.reviewed &&
          !a.isReviewed) {
        return false;
      } else if (_filterState.selectedStatus == AlertStatus.dismissed &&
          !a.isDismissed) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAlerts;

    return LayoutBuilder(
      builder: (context, screenConstraints) {
        final isMobile = screenConstraints.maxWidth < 600;
        final hPadding = isMobile
            ? 12.0
            : (screenConstraints.maxWidth < 1000 ? 16.0 : 24.0);
        final vPadding = isMobile ? 14.0 : 24.0;

        return Material(
          type: MaterialType.transparency,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          // 1. Header Context Banner
          AlertsHeaderBanner(
            fileName: widget.fileName,
            analysisDate: widget.analysisDate,
            onExportPdf: () {
              widget.onExportPdf?.call();
              _showFeedback('جاري تصدير تقرير التنبيهات بصيغة PDF...');
            },
            onExportCsv: () {
              widget.onExportCsv?.call();
              _showFeedback('جاري تنزيل سجل الملاحظات كملف CSV...');
            },
          ),
          const SizedBox(height: 20),

          // 2. Summary KPI Cards (5 balanced cards)
          AlertsSummaryKpiCards(
            totalAlerts: _alerts.length + 4, // 8 total
            needReviewCount: _alerts.where((a) => !a.isReviewed).length,
            opportunitiesCount: 3,
            dataQualityCount: 2,
            impactedProductsCount: 14,
          ),
          const SizedBox(height: 20),

          // 3. Search & Filter Bar
          AlertsFilterBar(
            filterState: _filterState,
            onFilterChanged: (newState) {
              setState(() => _filterState = newState);
            },
            onReset: () {
              setState(() => _filterState = const AlertsFilterState());
              _showFeedback('تمت إعادة ضبط فلاتر البحث.');
            },
          ),
          const SizedBox(height: 24),

          // 4. Main Two-Column Layout (7 cols alerts / 5 cols recommendations)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 1050;

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Alerts & Evidence Column (7 cols ratio = ~58%)
                    Expanded(
                      flex: 7,
                      child: _buildAlertsColumn(filtered),
                    ),
                    const SizedBox(width: 24),

                    // AI Recommendations Column (5 cols ratio = ~42%)
                    Expanded(
                      flex: 5,
                      child: _buildRecommendationsColumn(),
                    ),
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAlertsColumn(filtered),
                    const SizedBox(height: 28),
                    _buildRecommendationsColumn(),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 28),

          // 5. Historical Activity Table
          AlertsHistoryTable(
            records: _historyRecords,
            onFilterHistory: () =>
                _showFeedback('تصفية السجل التاريخي للتنبيهات.'),
            onExportArchive: () =>
                _showFeedback('جاري تصدير أرشيف التنبيهات السابقة...'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    ),
  );
},
);
  }

  Widget _buildAlertsColumn(List<AlertItem> alertsList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Column Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'التنبيهات الأهم والأدلة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B1C30),
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'ملاحظات تستحق الانتباه الفوري بناءً على تدقيق العمليات المسجلة',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCE9FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'عرض ${alertsList.length} من أصل 8',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1C30),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (alertsList.isEmpty)
          Container(
            padding: const EdgeInsets.all(36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5EEFF)),
            ),
            child: Column(
              children: const [
                Icon(
                  Icons.search_off_rounded,
                  size: 44,
                  color: Color(0xFF94A3B8),
                ),
                SizedBox(height: 10),
                Text(
                  'لا توجد تنبيهات مطابقة لخيارات الفلترة الحالية',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF475569),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'جرّب تغيير كلمات البحث أو إعادة تعيين الفلاتر.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                ),
              ],
            ),
          )
        else
          for (final alert in alertsList) ...[
            AlertPriorityCard(
              alert: alert,
              isEvidenceExpanded: _expandedEvidenceAlertId == alert.id,
              onToggleEvidence: () {
                setState(() {
                  _expandedEvidenceAlertId =
                      _expandedEvidenceAlertId == alert.id ? null : alert.id;
                });
              },
              onMarkReviewed: () => _markReviewed(alert),
              onDismiss: () => _dismissAlert(alert),
              onGoToProduct: () {
                widget.onNavigateToProduct?.call(alert.sku ?? alert.title);
                _showFeedback('الانتقال إلى بطاقة المنتج: ${alert.productName ?? alert.sku}');
              },
              onCustomAction: () {
                if (alert.id == 'ALERT-002') {
                  _showFeedback('تم فتح طلب توريد عاجل للأصناف الحرجة.');
                } else if (alert.id == 'ALERT-003') {
                  _showFeedback('جاري فحص قيود الحركات والمطابقة المحاسبية...');
                } else if (alert.id == 'ALERT-004') {
                  _showFeedback('عرض قائمة الـ 28 منتجاً القيادية.');
                }
              },
            ),

            // If evidence is expanded for this alert, render it directly below!
            if (_expandedEvidenceAlertId == alert.id && alert.evidence != null) ...[
              const SizedBox(height: 14),
              AlertEvidencePanel(
                title: 'لوحة تفاصيل الدليل التحليلي الموسع',
                subtitle: 'فحص عميق: تنبيه ${alert.title}',
                evidence: alert.evidence!,
                onClose: () => setState(() => _expandedEvidenceAlertId = null),
              ),
            ],
            const SizedBox(height: 14),
          ],
      ],
    );
  }

  Widget _buildRecommendationsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Column Header
        const Text(
          'التوصيات الذكية',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B1C30),
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'اقتراحات إجرائية مبنية على تقاطع المبيعات وأرصدة المخزون',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 16),

        // Recommendation Cards
        for (final rec in _recommendations) ...[
          RecommendationCard(
            item: rec,
            onAction: () => _showFeedback('تم تفعيل إجراء: "${rec.title}"'),
          ),
          const SizedBox(height: 14),
        ],

        // AI Logic Explanation Card
        const AiAnalysisLogicCard(),
      ],
    );
  }
}
