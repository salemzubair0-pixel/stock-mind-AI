import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../../core/theme/app_theme.dart';

class DataTableViewViewer extends StatefulWidget {
  final AnalysisResultModel result;

  const DataTableViewViewer({
    super.key,
    required this.result,
  });

  @override
  State<DataTableViewViewer> createState() => _DataTableViewViewerState();
}

class _DataTableViewViewerState extends State<DataTableViewViewer> {
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 0;
  final int _pageSize = 10;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 768;

    // Filter rows based on search query
    final filteredRows = widget.result.rows.where((row) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return row.any((cell) => cell != null && cell.toString().toLowerCase().contains(q));
    }).toList();

    final totalPages = (filteredRows.length / _pageSize).ceil().clamp(1, 9999);
    final startIndex = _currentPage * _pageSize;
    final endIndex = (startIndex + _pageSize).clamp(0, filteredRows.length);
    final pageRows = startIndex < filteredRows.length ? filteredRows.sublist(startIndex, endIndex) : <List<dynamic>>[];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Table header & search bar
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.table_view, color: AppTheme.primaryDark, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'معاينة سجلات الملف الفعلية',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${filteredRows.length} سجل',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'عرض البيانات المستخرجة مباشرة من الملف المرفوع',
                      style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Search Field
          TextField(
            controller: _searchController,
            onChanged: (val) {
              setState(() {
                _searchQuery = val.trim();
                _currentPage = 0;
              });
            },
            decoration: InputDecoration(
              hintText: 'ابحث في السجلات (اسم، رقم، تصنيف)...',
              hintStyle: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              prefixIcon: const Icon(Icons.search, size: 18, color: AppTheme.textSecondary),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _currentPage = 0;
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.background,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Horizontal scrollable table container
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: isMobile ? 320 : 600),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(AppTheme.background),
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                    ),
                    dataRowMinHeight: 40,
                    dataRowMaxHeight: 48,
                    horizontalMargin: 16,
                    columnSpacing: 24,
                    columns: [
                      const DataColumn(
                        label: Text('#', style: TextStyle(color: AppTheme.textSecondary)),
                      ),
                      for (final header in widget.result.headers)
                        DataColumn(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(header),
                              const SizedBox(width: 4),
                              _buildTypeBadge(widget.result.columnTypes[header] ?? 'text'),
                            ],
                          ),
                        ),
                    ],
                    rows: [
                      for (int i = 0; i < pageRows.length; i++)
                        DataRow(
                          color: WidgetStateProperty.resolveWith(
                            (states) => i.isEven ? Colors.transparent : AppTheme.background.withValues(alpha: 0.5),
                          ),
                          cells: [
                            DataCell(
                              Text(
                                '${startIndex + i + 1}',
                                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                              ),
                            ),
                            for (int c = 0; c < widget.result.headers.length; c++)
                              DataCell(
                                Text(
                                  _formatCellValue(c < pageRows[i].length ? pageRows[i][c] : null),
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Pagination Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'عرض ${startIndex + 1} - $endIndex من إجمالي ${filteredRows.length} سجل',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: _currentPage > 0
                        ? () => setState(() => _currentPage--)
                        : null,
                    icon: const Icon(Icons.chevron_right, size: 20),
                    tooltip: 'الصفحة السابقة',
                  ),
                  Text(
                    '$_currentPage + 1 / $totalPages',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: _currentPage < totalPages - 1
                        ? () => setState(() => _currentPage++)
                        : null,
                    icon: const Icon(Icons.chevron_left, size: 20),
                    tooltip: 'الصفحة التالية',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    IconData icon;
    Color color;

    switch (type) {
      case 'numeric':
        icon = Icons.numbers;
        color = Colors.green;
        break;
      case 'date':
        icon = Icons.calendar_today;
        color = Colors.blue;
        break;
      default:
        icon = Icons.text_fields;
        color = Colors.purple;
    }

    return Icon(icon, size: 12, color: color);
  }

  String _formatCellValue(dynamic val) {
    if (val == null) return '-';
    final s = val.toString();
    return s.isEmpty ? '-' : s;
  }
}
