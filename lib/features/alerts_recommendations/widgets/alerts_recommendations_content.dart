import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';
import 'alert_evidence_panel.dart';
import 'alert_priority_card.dart';
import 'alerts_filter_bar.dart';
import 'alerts_header_banner.dart';
import 'alerts_summary_kpi_cards.dart';
import 'ai_analysis_logic_card.dart';
import 'recommendation_card.dart';

class AlertsRecommendationsContent extends StatefulWidget {
  final String fileName;
  final String analysisDate;
  final Map<String, dynamic>? analysis;
  // Kept for compatibility with the legacy mobile dashboard caller.
  final ValueChanged<String>? onNavigateToProduct;

  const AlertsRecommendationsContent({
    super.key,
    this.fileName = 'ملف التحليل',
    this.analysisDate = 'نتائج التحليل الحالية',
    this.analysis,
    this.onNavigateToProduct,
  });

  @override
  State<AlertsRecommendationsContent> createState() =>
      _AlertsRecommendationsContentState();
}

class _AlertsRecommendationsContentState
    extends State<AlertsRecommendationsContent> {
  late AlertsDashboardData _dashboardData;
  AlertsFilterState _filterState = const AlertsFilterState();
  String? _expandedEvidenceAlertId;

  @override
  void initState() {
    super.initState();
    _dashboardData = AlertsDashboardData.fromAnalysis(widget.analysis);
  }

  @override
  void didUpdateWidget(covariant AlertsRecommendationsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.analysis != widget.analysis) {
      _dashboardData = AlertsDashboardData.fromAnalysis(widget.analysis);
      _filterState = const AlertsFilterState();
      _expandedEvidenceAlertId = null;
    }
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: const Color(0xFF005C55),
        ),
      );
  }

  void _markReviewed(AlertItem alert) {
    setState(() => alert.isReviewed = true);
    _showFeedback('تمت مراجعة التنبيه في العرض الحالي فقط.');
  }

  void _dismissAlert(AlertItem alert) {
    setState(() => alert.isDismissed = true);
    _showFeedback('تم إخفاء التنبيه من العرض الحالي.');
  }

  List<AlertItem> get _filteredAlerts {
    return _dashboardData.alerts.where((alert) {
      if (alert.isDismissed &&
          _filterState.selectedStatus != AlertStatus.dismissed) {
        return false;
      }

      final query = _filterState.searchQuery.trim().toLowerCase();
      if (query.isNotEmpty) {
        final searchable = <String>[
          alert.title,
          alert.description,
          alert.categoryLabel,
          ...alert.affectedProducts,
        ].join(' ').toLowerCase();
        if (!searchable.contains(query)) return false;
      }

      if (_filterState.selectedCategory != AlertCategory.all &&
          alert.category != _filterState.selectedCategory) {
        return false;
      }

      if (_filterState.selectedSeverity != null &&
          alert.severity != _filterState.selectedSeverity) {
        return false;
      }

      switch (_filterState.selectedStatus) {
        case AlertStatus.all:
          break;
        case AlertStatus.newAlert:
          if (alert.isReviewed || alert.isDismissed) return false;
          break;
        case AlertStatus.reviewed:
          if (!alert.isReviewed || alert.isDismissed) return false;
          break;
        case AlertStatus.dismissed:
          if (!alert.isDismissed) return false;
          break;
      }

      return true;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filteredAlerts = _filteredAlerts;
    final hasAnalysis = widget.analysis != null && widget.analysis!.isNotEmpty;
    final unreviewedCount = _dashboardData.alerts
        .where((alert) => !alert.isReviewed && !alert.isDismissed)
        .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;
        final horizontalPadding = isNarrow
            ? 12.0
            : (constraints.maxWidth < 1000 ? 16.0 : 24.0);

        return Material(
          type: MaterialType.transparency,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: isNarrow ? 14 : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AlertsHeaderBanner(
                  fileName: widget.fileName,
                  analysisDate: widget.analysisDate,
                  hasAnalysis: hasAnalysis,
                ),
                const SizedBox(height: 20),
                if (!hasAnalysis)
                  _buildNoAnalysisState()
                else ...[
                  AlertsSummaryKpiCards(
                    totalAlerts: _dashboardData.alerts.length,
                    needReviewCount: unreviewedCount,
                    opportunitiesCount: _dashboardData.recommendations.length,
                    dataQualityCount: _dashboardData.dataQualityFindingTypes,
                    impactedProductsCount: _dashboardData.impactedProductsCount,
                  ),
                  const SizedBox(height: 20),
                  AlertsFilterBar(
                    filterState: _filterState,
                    onFilterChanged: (newState) {
                      setState(() => _filterState = newState);
                    },
                    onReset: () {
                      setState(() => _filterState = const AlertsFilterState());
                      _showFeedback('تمت إعادة ضبط فلاتر التنبيهات.');
                    },
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, contentConstraints) {
                      final isWide = contentConstraints.maxWidth >= 1050;
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _buildAlertsColumn(filteredAlerts),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 5,
                              child: _buildRecommendationsColumn(),
                            ),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildAlertsColumn(filteredAlerts),
                          const SizedBox(height: 28),
                          _buildRecommendationsColumn(),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildDataChecksSection(),
                  const SizedBox(height: 20),
                  const AiAnalysisLogicCard(),
                ],
                const SizedBox(height: 28),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoAnalysisState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EEFF)),
      ),
      child: const Column(
        children: [
          Icon(Icons.analytics_outlined, size: 42, color: Color(0xFF64748B)),
          SizedBox(height: 12),
          Text(
            'لا توجد نتائج تحليل لعرضها',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B1C30),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'ارجع إلى لوحة التحليل وافتح هذه الشاشة بعد اكتمال تحليل الملف.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsColumn(List<AlertItem> alertsList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'التنبيهات والأدلة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B1C30),
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'نتائج فعلية لقواعد الفحص المطبقة على الملف الحالي',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${alertsList.length} نتيجة',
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
          _buildEmptyListState(
            icon: Icons.check_circle_outline_rounded,
            title: 'لا توجد تنبيهات مطابقة',
            message: 'لم تظهر نتائج ضمن خيارات البحث والفلترة الحالية.',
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
            ),
            if (_expandedEvidenceAlertId == alert.id) ...[
              const SizedBox(height: 12),
              AlertEvidencePanel(
                title: 'تفاصيل نتيجة الفحص',
                subtitle: alert.title,
                evidence: alert.evidence,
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
        const Text(
          'التوصيات المبنية على التحليل',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B1C30),
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'اقتراحات استرشادية مرتبطة بالقيم المحسوبة في الملف',
          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 16),
        if (_dashboardData.recommendations.isEmpty)
          _buildEmptyListState(
            icon: Icons.lightbulb_outline_rounded,
            title: 'لا توجد توصيات محددة',
            message: 'لم تتحقق حاليًا شروط أي قاعدة توصية متاحة.',
          )
        else
          for (final recommendation in _dashboardData.recommendations) ...[
            RecommendationCard(item: recommendation),
            const SizedBox(height: 14),
          ],
      ],
    );
  }

  Widget _buildDataChecksSection() {
    final unavailable = _dashboardData.unavailableChecks;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EEFF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.fact_check_outlined, color: Color(0xFF005C55), size: 21),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'مراجعة جودة البيانات واكتمال الفحوصات',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1C30),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _dashboardData.qualityInterpretation,
            style: const TextStyle(
              fontSize: 12,
              height: 1.55,
              color: Color(0xFF495167),
            ),
          ),
          if (unavailable.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 17, color: Color(0xFF8A5200)),
                const SizedBox(width: 7),
                Text(
                  'فحوصات لم تتوفر بيانات كافية لتنفيذها (${unavailable.length})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF704000),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final check in unavailable) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF4E2BD)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      check.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF49320D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      check.reason,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: Color(0xFF704000),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else if (_dashboardData.hasConsistencyChecksInfo) ...[
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.check_circle_outline,
                    size: 16, color: Color(0xFF006C49)),
                SizedBox(width: 6),
                Text(
                  'كل فحوصات الاتساق المعلنة قابلة للتنفيذ.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF006C49)),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            const Text(
              'لم يرسل التحليل معلومات كافية عن توفر فحوصات الاتساق.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyListState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: const Color(0xFF64748B)),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B1C30),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF64748B),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
