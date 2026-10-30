import 'package:flutter/material.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';
import 'analyst_message_cards.dart';

/// Center Column: Main Active Conversation Workspace
class AnalystConversationWorkspace extends StatefulWidget {
  final List<AnalystChatMessage> messages;
  final String activeFileName;
  final String fileStats;
  final bool isStreaming;
  final ValueChanged<String> onSendMessage;
  final VoidCallback? onChangeSource;
  final VoidCallback? onExportPdf;
  final VoidCallback? onClearSession;
  final ValueChanged<String>? onSelectQuestion;

  const AnalystConversationWorkspace({
    super.key,
    required this.messages,
    required this.activeFileName,
    this.fileStats = '(100 صف × 12 عمود)',
    this.isStreaming = false,
    required this.onSendMessage,
    this.onChangeSource,
    this.onExportPdf,
    this.onClearSession,
    this.onSelectQuestion,
  });

  @override
  State<AnalystConversationWorkspace> createState() =>
      _AnalystConversationWorkspaceState();
}

class _AnalystConversationWorkspaceState
    extends State<AnalystConversationWorkspace> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    widget.onSendMessage(text);

    // Auto-scroll to bottom after frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showChartModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 580,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.bar_chart_rounded,
                            color: SmartAnalystTheme.primary),
                        SizedBox(width: 8),
                        Text(
                          'المخطط البياني التفصيلي لتراجع المبيعات',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: SmartAnalystTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.auto_graph_rounded,
                            size: 48, color: SmartAnalystTheme.primary),
                        SizedBox(height: 8),
                        Text(
                          'فارق الطلب الشهري: 2,540 -> 2,180 علبة (-14.2%)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: SmartAnalystTheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'قيمة التراجع النقدي: 19,600 ر.س خلال 30 يومًا',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: SmartAnalystTheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SmartAnalystTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('إغلاق'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDataTableModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 620,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.table_view_rounded,
                            color: SmartAnalystTheme.secondary),
                        SizedBox(width: 8),
                        Text(
                          'جدول معاملات كريم الترطيب الليلي (سبتمبر)',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SmartAnalystTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1.2),
                      2: FlexColumnWidth(1.2),
                      3: FlexColumnWidth(1.5),
                    },
                    children: const [
                      TableRow(
                        decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: SmartAnalystTheme.outlineVariant)),
                        ),
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('التاريخ',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('الكمية المباعة',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('سعر الوحدة',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('الإجمالي',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('2024-09-05',
                                style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('720 علبة',
                                style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child:
                                Text('54 ر.س', style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('38,880 ر.س',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace')),
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('2024-09-18',
                                style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('680 علبة',
                                style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child:
                                Text('54 ر.س', style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('36,720 ر.س',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace')),
                          ),
                        ],
                      ),
                      TableRow(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('2024-09-28',
                                style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('780 علبة',
                                style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child:
                                Text('54 ر.س', style: TextStyle(fontSize: 11)),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text('42,120 ر.س',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SmartAnalystTheme.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('إغلاق الجدول'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSqlModal(BuildContext context, String? sql) {
    final query = sql ??
        '''SELECT 
    product_name,
    SUM(quantity_sold) as total_units,
    SUM(quantity_sold * unit_price) as total_revenue
FROM sales_transactions
WHERE transaction_date BETWEEN '2024-09-01' AND '2024-09-30'
  AND product_name = 'كريم الترطيب الليلي'
GROUP BY product_name;''';

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 580,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.code_rounded,
                            color: SmartAnalystTheme.primary),
                        SizedBox(width: 8),
                        Text(
                          'استعلام SQL التحليلي المطبق',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    query,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Color(0xFF38BDF8),
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('تم نسخ استعلام SQL'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          backgroundColor: SmartAnalystTheme.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('نسخ الاستعلام'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SmartAnalystTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerTitleAndStatus() {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: SmartAnalystTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.psychology_rounded,
            size: 22,
            color: SmartAnalystTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Text(
                    'محادثة تحليل البيانات',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: SmartAnalystTheme.onSurface,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.secondaryContainer
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'جلسة تحقق رقمية',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: SmartAnalystTheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: SmartAnalystTheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'البيانات متاحة للتحليل الفوري',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: SmartAnalystTheme.secondary,
                      ),
                    ),
                    const Text(' • ',
                        style: TextStyle(color: SmartAnalystTheme.outline)),
                    Text(
                      widget.activeFileName,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: SmartAnalystTheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.fileStats,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: SmartAnalystTheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBannerActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: widget.onChangeSource,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: SmartAnalystTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.swap_horiz_rounded,
                    size: 15, color: SmartAnalystTheme.primary),
                SizedBox(width: 4),
                Text(
                  'تغيير المصدر',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: SmartAnalystTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
          color: SmartAnalystTheme.onSurfaceVariant,
          onPressed: widget.onExportPdf,
          tooltip: 'تصدير كـ PDF',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: const Icon(Icons.clear_all_rounded, size: 19),
          color: SmartAnalystTheme.onSurfaceVariant,
          onPressed: widget.onClearSession,
          tooltip: 'مسح سجل الجلسة',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Conversation Top Banner / Header
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SmartAnalystTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: SmartAnalystTheme.cardShadow,
          ),
          child: LayoutBuilder(
            builder: (context, bannerConstraints) {
              final isCompact = bannerConstraints.maxWidth < 450;
              if (isCompact) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.psychology_rounded,
                              size: 15,
                              color: SmartAnalystTheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'محادثة تحليل البيانات',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: SmartAnalystTheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.picture_as_pdf_outlined,
                              size: 18),
                          tooltip: 'تصدير PDF',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 28, minHeight: 28),
                          onPressed: widget.onExportPdf,
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_sweep_outlined,
                              size: 18),
                          tooltip: 'مسح الجلسة',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 28, minHeight: 28),
                          onPressed: widget.onClearSession,
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _buildBannerTitleAndStatus()),
                  const SizedBox(width: 8),
                  _buildBannerActions(),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // 2. Scrollable Message Stream
        Expanded(
          child: ListView.separated(
            key: const Key('analyst_messages_list'),
            controller: _scrollController,
            itemCount: widget.messages.length + (widget.isStreaming ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index < widget.messages.length) {
                final message = widget.messages[index];
                if (message.sender == AnalystMessageSender.user) {
                  return UserMessageBubble(message: message);
                } else if (message.suggestedQuestions != null &&
                    message.suggestedQuestions!.isNotEmpty) {
                  return AiWelcomeCard(
                    message: message,
                    onSelectQuestion: widget.onSelectQuestion,
                  );
                } else {
                  return AiAnalyticalResponseCard(
                    message: message,
                    onShowChart: () => _showChartModal(context),
                    onShowDataTable: () => _showDataTableModal(context),
                    onShowSql: () => _showSqlModal(context, message.sqlQuery),
                  );
                }
              } else {
                return const AiStreamingIndicatorCard();
              }
            },
          ),
        ),
        const SizedBox(height: 12),

        // 3. Message Composer Area (Anchored Bottom)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SmartAnalystTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: SmartAnalystTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Active Context Tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color:
                            SmartAnalystTheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.attach_file_rounded,
                            size: 13,
                            color: SmartAnalystTheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              widget.activeFileName,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: SmartAnalystTheme.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.shield_outlined,
                        size: 13,
                        color: SmartAnalystTheme.secondary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'جلسة معالجة معزولة',
                        style: TextStyle(
                          fontSize: 10,
                          color: SmartAnalystTheme.outline,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Textarea input box with inner actions
              Container(
                decoration: BoxDecoration(
                  color: SmartAnalystTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Text Input
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        maxLines: 3,
                        minLines: 1,
                        style: const TextStyle(fontSize: 13),
                        decoration: const InputDecoration(
                          hintText:
                              'اسأل عن مبيعاتك أو مخزونك أو نتائج التحليل...',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: SmartAnalystTheme.outline,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        onSubmitted: (_) => _handleSend(),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Inner Action Buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_link_rounded, size: 20),
                          color: SmartAnalystTheme.onSurfaceVariant,
                          tooltip: 'إرفاق جدول إضافي',
                          onPressed: widget.onChangeSource,
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _handleSend,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: SmartAnalystTheme.primary,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: SmartAnalystTheme.buttonShadow,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'إرسال',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.send_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Hint underneath
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Expanded(
                    child: Text(
                      'اضغط Enter للإرسال المباشر، و Shift + Enter لسطر جديد.',
                      style: TextStyle(
                        fontSize: 10,
                        color: SmartAnalystTheme.outline,
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'StockMind Quant v2.4',
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      color: SmartAnalystTheme.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
