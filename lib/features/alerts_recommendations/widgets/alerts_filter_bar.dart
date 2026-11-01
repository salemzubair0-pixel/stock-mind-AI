import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';

class AlertsFilterBar extends StatefulWidget {
  final AlertsFilterState filterState;
  final ValueChanged<AlertsFilterState> onFilterChanged;
  final VoidCallback onReset;

  const AlertsFilterBar({
    super.key,
    required this.filterState,
    required this.onFilterChanged,
    required this.onReset,
  });

  @override
  State<AlertsFilterBar> createState() => _AlertsFilterBarState();
}

class _AlertsFilterBarState extends State<AlertsFilterBar> {
  late final TextEditingController _searchController;
  late AlertsFilterState _currentState;

  @override
  void initState() {
    super.initState();
    _currentState = widget.filterState;
    _searchController = TextEditingController(text: _currentState.searchQuery);
  }

  @override
  void didUpdateWidget(covariant AlertsFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filterState != widget.filterState) {
      _currentState = widget.filterState;
      if (_searchController.text != _currentState.searchQuery) {
        _searchController.text = _currentState.searchQuery;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    widget.onFilterChanged(
      _currentState.copyWith(searchQuery: _searchController.text.trim()),
    );
  }

  void _resetFilter() {
    _searchController.clear();
    setState(() => _currentState = const AlertsFilterState());
    widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FF),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: const Color(0xFFE5EEFF)),
            ),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _applyFilter(),
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'ابحث بعنوان التنبيه أو المنتج أو الرمز...',
                hintStyle: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF6E7977),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: Color(0xFF6E7977),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'مسح البحث',
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilter();
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildDropdown<AlertCategory>(
                value: _currentState.selectedCategory,
                items: const [
                  DropdownMenuItem(
                    value: AlertCategory.all,
                    child: Text('كل أنواع التنبيهات'),
                  ),
                  DropdownMenuItem(
                    value: AlertCategory.sales,
                    child: Text('المبيعات'),
                  ),
                  DropdownMenuItem(
                    value: AlertCategory.inventory,
                    child: Text('المخزون'),
                  ),
                  DropdownMenuItem(
                    value: AlertCategory.dataQuality,
                    child: Text('جودة البيانات والمطابقة'),
                  ),
                ],
                onChanged: (category) {
                  if (category == null) return;
                  setState(() => _currentState =
                      _currentState.copyWith(selectedCategory: category));
                  _applyFilter();
                },
              ),
              _buildDropdown<AlertSeverity?>(
                value: _currentState.selectedSeverity,
                items: const [
                  DropdownMenuItem(
                    value: null,
                    child: Text('كل مستويات الأهمية'),
                  ),
                  DropdownMenuItem(
                    value: AlertSeverity.high,
                    child: Text('مرتفع'),
                  ),
                  DropdownMenuItem(
                    value: AlertSeverity.medium,
                    child: Text('متوسط'),
                  ),
                  DropdownMenuItem(
                    value: AlertSeverity.info,
                    child: Text('معلوماتي'),
                  ),
                ],
                onChanged: (severity) {
                  setState(() {
                    _currentState = severity == null
                        ? _currentState.copyWith(clearSeverity: true)
                        : _currentState.copyWith(selectedSeverity: severity);
                  });
                  _applyFilter();
                },
              ),
              _buildDropdown<AlertStatus>(
                value: _currentState.selectedStatus,
                items: const [
                  DropdownMenuItem(
                    value: AlertStatus.all,
                    child: Text('كل الحالات'),
                  ),
                  DropdownMenuItem(
                    value: AlertStatus.newAlert,
                    child: Text('لم تتم المراجعة'),
                  ),
                  DropdownMenuItem(
                    value: AlertStatus.reviewed,
                    child: Text('تمت المراجعة'),
                  ),
                  DropdownMenuItem(
                    value: AlertStatus.dismissed,
                    child: Text('تم التجاهل في العرض الحالي'),
                  ),
                ],
                onChanged: (status) {
                  if (status == null) return;
                  setState(() => _currentState =
                      _currentState.copyWith(selectedStatus: status));
                  _applyFilter();
                },
              ),
              ElevatedButton(
                onPressed: _applyFilter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005C55),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'تطبيق البحث',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: _resetFilter,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF4FF),
                  foregroundColor: const Color(0xFF0B1C30),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'إعادة التعيين',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isDense: true,
          icon: const Icon(
            Icons.expand_more_rounded,
            size: 18,
            color: Color(0xFF495167),
          ),
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0B1C30),
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
