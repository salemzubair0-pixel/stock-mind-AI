import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';

class AlertsHistoryTable extends StatefulWidget {
  final List<AlertHistoryRecord> records;
  final VoidCallback onFilterHistory;
  final VoidCallback onExportArchive;

  const AlertsHistoryTable({
    super.key,
    required this.records,
    required this.onFilterHistory,
    required this.onExportArchive,
  });

  @override
  State<AlertsHistoryTable> createState() => _AlertsHistoryTableState();
}

class _AlertsHistoryTableState extends State<AlertsHistoryTable> {
  int _currentPage = 1;
  final int _totalPages = 7;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 750;
        final tablePadding = EdgeInsets.all(isNarrow ? 14 : 22);

        final titleCol = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'سجل التنبيهات والمراجعات السابقة',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B1C30),
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'توثيق القرارات والإجراءات التي تمت معالجتها على التنبيهات الصادرة سابقاً',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        );

        final buttonsWrap = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: widget.onFilterHistory,
              icon: const Icon(Icons.filter_list_rounded,
                  size: 16, color: Color(0xFF0B1C30)),
              label: const Text(
                'تصفية السجل',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1C30),
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFEFF4FF),
                side: const BorderSide(color: Color(0xFFDCE9FF)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: widget.onExportArchive,
              icon: const Icon(Icons.file_download_outlined,
                  size: 16, color: Color(0xFF0B1C30)),
              label: const Text(
                'تصدير الأرشيف',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1C30),
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFEFF4FF),
                side: const BorderSide(color: Color(0xFFDCE9FF)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        );

        return Container(
          padding: tablePadding,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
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
              // Header Section
              if (isNarrow) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleCol,
                    const SizedBox(height: 12),
                    buttonsWrap,
                  ],
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: titleCol),
                    const SizedBox(width: 12),
                    buttonsWrap,
                  ],
                ),
              ],
              const SizedBox(height: 18),

          // Responsive Table / Scrollable
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 1080),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1.3), // التاريخ
                    1: FlexColumnWidth(2.8), // عنوان الملاحظة
                    2: FlexColumnWidth(1.2), // النوع
                    3: FlexColumnWidth(1.2), // مستوى الأهمية
                    4: FlexColumnWidth(1.8), // الصنف / الفئة
                    5: FlexColumnWidth(1.8), // حالة المراجعة
                    6: FlexColumnWidth(2.6), // الإجراء المتخذ
                  },
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    // Header Row
                    TableRow(
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF4FF),
                      ),
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'تاريخ التنبيه',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'عنوان الملاحظة',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'النوع',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'مستوى الأهمية',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'الصنف / الفئة المرتبطة',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'حالة المراجعة',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          child: Text(
                            'الإجراء المتخذ',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF495167),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Data Rows
                    for (final record in widget.records)
                      TableRow(
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFE5EEFF),
                              width: 1,
                            ),
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Text(
                              record.date,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Text(
                              record.title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0B1C30),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Text(
                              record.type,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF495167),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: record.severity.containerColor,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  record.severity.label.split(' ').first,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: record.severity.onContainerColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Text(
                              record.skuOrCategory,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0B1C30),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: record.status == 'تمت المعالجة'
                                      ? const Color(0xFF6CF8BB)
                                          .withValues(alpha: 0.35)
                                      : record.status == 'تمت المراجعة'
                                          ? const Color(0xFFE5EEFF)
                                          : const Color(0xFF005C55)
                                              .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        record.statusIcon,
                                        size: 13,
                                        color: record.status == 'تمت المعالجة'
                                            ? const Color(0xFF00714D)
                                            : record.status == 'تمت المراجعة'
                                                ? const Color(0xFF0B1C30)
                                                : const Color(0xFF005C55),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        record.status,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: record.status == 'تمت المعالجة'
                                              ? const Color(0xFF00714D)
                                              : record.status == 'تمت المراجعة'
                                                  ? const Color(0xFF0B1C30)
                                                  : const Color(0xFF005C55),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            child: Text(
                              record.actionTaken,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF495167),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Pagination Bar
          LayoutBuilder(
            builder: (context, pagConstraints) {
              final isSmall = pagConstraints.maxWidth < 650;
              final infoText = const Text(
                'عرض 1 إلى 5 من إجمالي 34 تنبيهاً مسجلاً في السجل التاريخي',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                ),
              );

              final buttons = SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _currentPage > 1
                          ? () => setState(() => _currentPage--)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 4),
                    for (int page = 1; page <= 3; page++) ...[
                      InkWell(
                        onTap: () => setState(() => _currentPage = page),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _currentPage == page
                                ? const Color(0xFF005C55)
                                : const Color(0xFFEFF4FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$page',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _currentPage == page
                                  ? Colors.white
                                  : const Color(0xFF0B1C30),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    const Text('...'),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => setState(() => _currentPage = _totalPages),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _currentPage == _totalPages
                              ? const Color(0xFF005C55)
                              : const Color(0xFFEFF4FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$_totalPages',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _currentPage == _totalPages
                                ? Colors.white
                                : const Color(0xFF0B1C30),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: _currentPage < _totalPages
                          ? () => setState(() => _currentPage++)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );

              if (isSmall) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    infoText,
                    const SizedBox(height: 10),
                    buttons,
                  ],
                );
              } else {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: infoText),
                    const SizedBox(width: 12),
                    buttons,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  },
);
  }
}
