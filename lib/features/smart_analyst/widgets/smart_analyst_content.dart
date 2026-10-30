import 'package:flutter/material.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';
import 'analyst_chat_history_sidebar.dart';
import 'analyst_context_sidebar.dart';
import 'analyst_conversation_workspace.dart';

/// The 3-Column Workspace Content View for Smart Analyst ("المحلل الذكي").
/// Can be displayed standalone or embedded seamlessly within other screens/dashboards.
class SmartAnalystContent extends StatefulWidget {
  final String fileName;
  final VoidCallback? onBackToDashboard;
  final VoidCallback? onChangeSource;

  const SmartAnalystContent({
    super.key,
    this.fileName = 'مبيعات_سبتمبر.xlsx',
    this.onBackToDashboard,
    this.onChangeSource,
  });

  @override
  State<SmartAnalystContent> createState() => _SmartAnalystContentState();
}

class _SmartAnalystContentState extends State<SmartAnalystContent> {
  late String _activeSessionId;
  late List<AnalystChatSession> _sessions;
  late List<AnalystChatMessage> _messages;
  late AnalystDataSourceContext _contextData;
  bool _isStreaming = false;
  double _conservatismLevel = 0.7; // Degree of conservatism (درجة التحفظ)

  @override
  void initState() {
    super.initState();
    _activeSessionId = 'chat_1';
    _initDefaultData();
  }

  void _initDefaultData() {
    _sessions = [
      AnalystChatSession(
        id: 'chat_1',
        title: 'تحليل تراجع المبيعات',
        fileName: widget.fileName,
        timestamp: 'اليوم، 11:20 ص',
        icon: Icons.trending_down_rounded,
        isActive: true,
      ),
      const AnalystChatSession(
        id: 'chat_2',
        title: 'المنتجات الأعلى ربحية',
        fileName: 'بيانات_الربع_الثالث.csv',
        timestamp: 'أمس',
        icon: Icons.stars_rounded,
      ),
      const AnalystChatSession(
        id: 'chat_3',
        title: 'مراجعة المخزون الراكد',
        fileName: 'مخزون_الرياض.xlsx',
        timestamp: '14 أكتوبر',
        icon: Icons.warehouse_rounded,
      ),
      const AnalystChatSession(
        id: 'chat_4',
        title: 'مقارنة أداء الفترات',
        fileName: 'المبيعات_السنوية.csv',
        timestamp: '12 أكتوبر',
        icon: Icons.compare_arrows_rounded,
      ),
      const AnalystChatSession(
        id: 'chat_5',
        title: 'فهم التنبيهات الأخيرة',
        fileName: 'سجل_التنبيهات.log',
        timestamp: '10 أكتوبر',
        icon: Icons.warning_amber_rounded,
      ),
    ];

    _contextData = AnalystDataSourceContext(
      fileName: widget.fileName,
      status: 'جاهز',
      inspectedRows: 100,
      registeredItems: 184,
      qualityScore: 92,
      qualityLabel: 'ممتاز',
      availableTopics: const [
        'المبيعات الشهرية',
        'حركة المخزون',
        'هوامش الربح',
        'توزيع الفروع',
        'التنبيهات السابقة',
      ],
    );

    _messages = [
      // Message 1: AI Assistant Welcome Card
      const AnalystChatMessage(
        id: 'msg_1',
        sender: AnalystMessageSender.ai,
        senderName: 'المحلل الذكي (StockMind AI)',
        timestamp: '11:15 ص',
        text:
            'مرحبًا د. طارق! أنا المحلل الذكي في StockMind AI. قمت بفحص ومطابقة ملف مبيعات_سبتمبر.xlsx بالكامل. يمكنني مساعدتك في كشف أنماط التراجع، واحتساب هوامش الربحية الموزونة، وفهم الاختناقات في تدفقات المخزون بدقة بالغة.',
        trustNotice:
            'ستعتمد إجاباتي حصريًا على البيانات المقروءة فعليًا من الجداول المحملة، وسأنبهك صراحة فور وجود بيانات مفقودة أو متغيرات غير مدرجة في النموذج.',
        suggestedQuestions: [
          AnalystSuggestedQuestion(
            id: 'q1',
            text: 'ما المنتجات الأكثر مبيعًا؟',
            icon: Icons.trending_up,
            iconColor: SmartAnalystTheme.secondary,
          ),
          AnalystSuggestedQuestion(
            id: 'q2',
            text: 'هل توجد مؤشرات على تراجع المبيعات؟',
            icon: Icons.warning_amber_rounded,
            iconColor: SmartAnalystTheme.error,
          ),
          AnalystSuggestedQuestion(
            id: 'q3',
            text: 'ما المنتجات التي تحتاج مراجعة المخزون؟',
            icon: Icons.inventory_2_outlined,
            iconColor: SmartAnalystTheme.primary,
          ),
          AnalystSuggestedQuestion(
            id: 'q4',
            text: 'ما أهم التوصيات التشغيلية لتعظيم الربح؟',
            icon: Icons.tips_and_updates_outlined,
            iconColor: SmartAnalystTheme.primaryContainer,
          ),
        ],
      ),

      // Message 2: User Prompt
      const AnalystChatMessage(
        id: 'msg_2',
        sender: AnalystMessageSender.user,
        senderName: 'د. طارق السعدي',
        timestamp: '11:22 ص',
        text:
            'لماذا تراجعت مبيعات كريم الترطيب الليلي في الفترة الأخيرة مقارنة بالشهر السابق؟ وهل هناك بيانات محددة تدعم هذا التراجع؟',
      ),

      // Message 3: AI Analytical Deep Response
      const AnalystChatMessage(
        id: 'msg_3',
        sender: AnalystMessageSender.ai,
        senderName: 'المحلل الذكي (StockMind v2.4)',
        timestamp: '11:23 ص',
        text:
            'بناءً على فحص سجلات المعاملات في ملف مبيعات_سبتمبر.xlsx، تم رصد تراجع كمي مباشر في مبيعات صنف "كريم الترطيب الليلي" بنسبة -14.2% مقارنة بالشهر السابق، ما يعادل انخفاضًا نقديًا قدره 19,600 ر.س.',
        evidenceComparison: EvidenceComparison(
          previousPeriod: EvidencePeriodData(
            label: 'الفترة السابقة (أغسطس)',
            revenue: '137,800 ر.س',
            unitsSold: '2,540 علبة مباعة',
            isBaseline: true,
          ),
          currentPeriod: EvidencePeriodData(
            label: 'الفترة الحالية (سبتمبر)',
            revenue: '118,200 ر.س',
            unitsSold: '2,180 علبة مباعة',
          ),
          diffRevenue: '-19,600 ر.س',
          diffPercentage: '-14.16% وتيرة الهبوط',
          revenueGap: 'فجوة الإيراد: 19,600 ر.س',
          currentPeriodPercentage: 85.8,
        ),
        transparencyNote:
            'انخفاض المبيعات وحده يصف النتيجة المحاسبية دون إثبات السبب الجذري المطلق؛ يتطلب تأكيد ما إذا كان الهبوط ناجمًا عن تغير سلوك المستهلك أو حملات ترويجية لمنافسين خارجيين دمج بيانات تسويقية وحصص سوقية غير مضمنة في ملف البيانات الحالي.',
        recommendedAction:
            'تفعيل حزمة بيع مشتركة ترويجية (Bundle) لدمج "كريم الترطيب الليلي" مع "سيروم الهيالورونيك القياسي" مع خصم 10%، وذلك لتعويض فجوة الطلب البالغة 360 علبة خلال الأسابيع القادمة واستعادة حجم التدفق النقدي.',
        metadataTrace: AnalystMetadataTrace(
          traceId: '#QNT-8841-SEP',
          fileName: 'مبيعات_سبتمبر.xlsx',
          sheetName: 'Transactions',
          metricFormula:
              'إجمالي المبيعات (total_sales = quantity_sold * unit_price)',
          columnsUsed: [
            'product_name',
            'transaction_date',
            'quantity_sold',
            'unit_price'
          ],
        ),
        sqlQuery: '''SELECT 
    product_name,
    SUM(quantity_sold) as total_units,
    SUM(quantity_sold * unit_price) as total_revenue
FROM sales_transactions
WHERE transaction_date BETWEEN '2024-09-01' AND '2024-09-30'
  AND product_name = 'كريم الترطيب الليلي'
GROUP BY product_name;''',
      ),
    ];
  }

  void _onSendMessage(String text) {
    setState(() {
      _messages.add(
        AnalystChatMessage(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          sender: AnalystMessageSender.user,
          senderName: 'د. طارق السعدي',
          timestamp: 'الآن',
          text: text,
        ),
      );
      _isStreaming = true;
    });

    // Simulate smart AI analytical reasoning after brief delay
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() {
        _isStreaming = false;
        _messages.add(
          AnalystChatMessage(
            id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
            sender: AnalystMessageSender.ai,
            senderName: 'المحلل الذكي (StockMind v2.4)',
            timestamp: 'الآن',
            text:
                'قمت بتحليل الاستعلام: "$text" ومقاطعته مع سجلات ملف ${widget.fileName}. تُشير المؤشرات المستخلصة إلى استقرار الهوامش الإجمالية بنسبة 32.4% مع تحسن طفيف في سرعة دوران المخزون للأصناف الأكثر حركة.',
            transparencyNote:
                'القيم المحسوبة مطابقة للبيانات المتاحة دون افتراض أي تدفقات خارجية.',
            recommendedAction:
                'يوصى بمراقبة دورة الشراء التالية وضبط حدود إعادة الطلب للحفاظ على توافر السيولة التشغيلية.',
          ),
        );
      });
    });
  }

  void _handleNewChat() {
    setState(() {
      final newId = 'chat_${_sessions.length + 1}';
      _sessions.insert(
        0,
        AnalystChatSession(
          id: newId,
          title: 'جلسة استفسار جديدة',
          fileName: widget.fileName,
          timestamp: 'الآن',
          icon: Icons.chat_bubble_outline_rounded,
          isActive: true,
        ),
      );
      _activeSessionId = newId;
      _messages = [
        const AnalystChatMessage(
          id: 'msg_welcome_new',
          sender: AnalystMessageSender.ai,
          senderName: 'المحلل الذكي (StockMind AI)',
          timestamp: 'الآن',
          text:
              'مرحبًا بك في جلسة جديدة! تفضل بطرح أي سؤال تحليلي حول أداء المبيعات أو حركة المخزون أو الأصناف الاستراتيجية.',
          suggestedQuestions: [
            AnalystSuggestedQuestion(
              id: 'q1',
              text: 'ما المنتجات الأكثر مبيعًا؟',
              icon: Icons.trending_up,
              iconColor: SmartAnalystTheme.secondary,
            ),
            AnalystSuggestedQuestion(
              id: 'q2',
              text: 'هل توجد مؤشرات على تراجع المبيعات؟',
              icon: Icons.warning_amber_rounded,
              iconColor: SmartAnalystTheme.error,
            ),
          ],
        ),
      ];
    });
  }

  void _handleRenameSession(String id) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إعادة تسمية الجلسة'),
          content: TextField(
            controller: textController,
            decoration: const InputDecoration(
              hintText: 'أدخل الاسم الجديد للجلسة...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  setState(() {
                    _sessions = _sessions.map((s) {
                      if (s.id == id) {
                        return s.copyWith(title: textController.text.trim());
                      }
                      return s;
                    }).toList();
                  });
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: SmartAnalystTheme.primary,
                  foregroundColor: Colors.white),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleDeleteSession(String id) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد من رغبتك في حذف هذه الجلسة التحليلية؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _sessions.removeWhere((s) => s.id == id);
                  if (_activeSessionId == id && _sessions.isNotEmpty) {
                    _activeSessionId = _sessions.first.id;
                  }
                });
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: SmartAnalystTheme.error,
                  foregroundColor: Colors.white),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTuneConservatismDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: const [
                Icon(Icons.tune_rounded, color: SmartAnalystTheme.primary),
                SizedBox(width: 8),
                Text('ضبط درجة التحفظ والصرامة الإحصائية'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تحدد درجة التحفظ مدى صرامة النموذج في رفض التنبؤات غير المكتملة رياضياً:',
                  style: TextStyle(
                    fontSize: 12,
                    color: SmartAnalystTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('مستوى التحفظ الحالي:'),
                    Text(
                      '${(_conservatismLevel * 100).toInt()}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: SmartAnalystTheme.primary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _conservatismLevel,
                  min: 0.1,
                  max: 1.0,
                  divisions: 9,
                  activeColor: SmartAnalystTheme.primary,
                  onChanged: (val) {
                    setDialogState(() => _conservatismLevel = val);
                    setState(() => _conservatismLevel = val);
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('مرن (توليدي)', style: TextStyle(fontSize: 10)),
                    Text('متوازن', style: TextStyle(fontSize: 10)),
                    Text('صارم للغاية (رياضي)', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SmartAnalystTheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('تطبيق الإعداد'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top App Breadcrumb & Status Bar (shown on desktop and tablet)
        if (MediaQuery.of(context).size.width >= 720)
          _buildTopStatusBar(),

        // Main 3-Column Workspace
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 1050) {
                return _build3ColumnDesktopLayout();
              } else if (constraints.maxWidth >= 720) {
                return _build2ColumnTabletLayout();
              } else {
                return _buildMobileWorkspaceLayout();
              }
            },
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // Top App Breadcrumb & Status Bar
  // =========================================================================
  Widget _buildTopStatusBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: SmartAnalystTheme.cardShadow,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 1050;
          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBreadcrumbsAndModelBadge(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: _buildMemoryMetricBadge()),
                    const SizedBox(width: 8),
                    _buildTuneButton(),
                  ],
                ),
              ],
            );
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildBreadcrumbsAndModelBadge()),
              const SizedBox(width: 12),
              Row(
                children: [
                  _buildMemoryMetricBadge(),
                  const SizedBox(width: 8),
                  _buildTuneButton(),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBreadcrumbsAndModelBadge() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.smart_toy_rounded,
            color: SmartAnalystTheme.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          const Text(
            'المحلل الذكي (StockMind AI)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: SmartAnalystTheme.onSurface,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            '/',
            style: TextStyle(color: SmartAnalystTheme.outline),
          ),
          const SizedBox(width: 6),
          const Text(
            'غرفة المحادثة والاستدلال الاستراتيجي',
            style: TextStyle(
              fontSize: 12.5,
              color: SmartAnalystTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color:
                  SmartAnalystTheme.secondaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: SmartAnalystTheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  'نموذج التحليل الاستنتاجي نشط (v2.4 Quant)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: SmartAnalystTheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryMetricBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(
            Icons.storage_rounded,
            size: 15,
            color: SmartAnalystTheme.primary,
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'الذاكرة التشغيلية: 12.8 ميجابايت مستهلكة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: SmartAnalystTheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTuneButton() {
    return InkWell(
      onTap: _showTuneConservatismDialog,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: SmartAnalystTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.tune_rounded,
              size: 15,
              color: SmartAnalystTheme.onSurface,
            ),
            SizedBox(width: 4),
            Text(
              'ضبط درجة التحفظ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: SmartAnalystTheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // Desktop 3-Column Layout (3 cols History, 6 cols Chat, 3 cols Context)
  // =========================================================================
  Widget _build3ColumnDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Right Column: Conversation History Sidebar (3 cols ~ 260px)
          SizedBox(
            width: 270,
            child: AnalystChatHistorySidebar(
              sessions: _sessions,
              activeSessionId: _activeSessionId,
              onSelectSession: (id) => setState(() => _activeSessionId = id),
              onNewChat: _handleNewChat,
              onRenameSession: _handleRenameSession,
              onDeleteSession: _handleDeleteSession,
            ),
          ),
          const SizedBox(width: 16),

          // 2. Center Column: Main Active Conversation Workspace (6 cols)
          Expanded(
            flex: 6,
            child: AnalystConversationWorkspace(
              messages: _messages,
              activeFileName: widget.fileName,
              isStreaming: _isStreaming,
              onSendMessage: _onSendMessage,
              onChangeSource: widget.onChangeSource,
              onClearSession: () => setState(() => _messages.clear()),
              onExportPdf: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('جاري تصدير محادثة المحلل كتقرير PDF...'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: SmartAnalystTheme.primary,
                  ),
                );
              },
              onSelectQuestion: (q) => _onSendMessage(q),
            ),
          ),
          const SizedBox(width: 16),

          // 3. Left Column: Contextual Data & System States Panel (3 cols ~ 270px)
          SizedBox(
            width: 270,
            child: AnalystContextSidebar(
              contextData: _contextData,
              onRequestMissingData: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                        'تم إرسال تنبيه لإضافة أعمدة التكاليف والخصومات المفقودة'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: SmartAnalystTheme.primary,
                  ),
                );
              },
              onRetryExecution: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('جاري إعادة فحص ومزامنة ترميز الحقول الزمنية...'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: SmartAnalystTheme.secondary,
                  ),
                );
              },
              onTopicSelected: (topic) =>
                  _onSendMessage('أريد تحليلاً تفصيلياً لمحور $topic'),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // Tablet 2-Column Layout (Chat in Center, Sidebar in Tab or drawer)
  // =========================================================================
  Widget _build2ColumnTabletLayout() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 240,
            child: AnalystChatHistorySidebar(
              sessions: _sessions,
              activeSessionId: _activeSessionId,
              onSelectSession: (id) => setState(() => _activeSessionId = id),
              onNewChat: _handleNewChat,
              onRenameSession: _handleRenameSession,
              onDeleteSession: _handleDeleteSession,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: AnalystConversationWorkspace(
              messages: _messages,
              activeFileName: widget.fileName,
              isStreaming: _isStreaming,
              onSendMessage: _onSendMessage,
              onChangeSource: widget.onChangeSource,
              onClearSession: () => setState(() => _messages.clear()),
              onSelectQuestion: (q) => _onSendMessage(q),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // Mobile Single-Column Workspace
  // =========================================================================
  Widget _buildMobileWorkspaceLayout() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: AnalystConversationWorkspace(
        messages: _messages,
        activeFileName: widget.fileName,
        isStreaming: _isStreaming,
        onSendMessage: _onSendMessage,
        onChangeSource: widget.onChangeSource,
        onClearSession: () => setState(() => _messages.clear()),
        onSelectQuestion: (q) => _onSendMessage(q),
      ),
    );
  }
}
