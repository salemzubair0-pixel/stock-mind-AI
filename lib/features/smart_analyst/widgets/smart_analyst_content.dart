import 'dart:convert';

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/backend_analysis_result.dart';
import '../../../core/models/backend_chat_response.dart';
import '../../../core/services/backend_api_service.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';
import 'analyst_chat_history_sidebar.dart';
import 'analyst_context_sidebar.dart';
import 'analyst_conversation_workspace.dart';

class _AnalystSessionSnapshot {
  final String analysisFingerprint;
  final String activeSessionId;
  final List<AnalystChatSession> sessions;
  final Map<String, List<AnalystChatMessage>> sessionMessages;
  final Map<String, String> conversationIds;
  final double conservatismLevel;

  const _AnalystSessionSnapshot({
    required this.analysisFingerprint,
    required this.activeSessionId,
    required this.sessions,
    required this.sessionMessages,
    required this.conversationIds,
    required this.conservatismLevel,
  });
}

/// The 3-Column Workspace Content View for Smart Analyst ("المحلل الذكي").
/// Can be displayed standalone or embedded seamlessly within other screens/dashboards.
class SmartAnalystContent extends StatefulWidget {
  final String fileName;
  final String? fileId;
  final BackendAnalysisResult? analysisResult;
  final VoidCallback? onBackToDashboard;
  final VoidCallback? onChangeSource;

  const SmartAnalystContent({
    super.key,
    this.fileName = 'ملف التحليل',
    this.fileId,
    this.analysisResult,
    this.onBackToDashboard,
    this.onChangeSource,
  });

  @override
  State<SmartAnalystContent> createState() => _SmartAnalystContentState();
}

class _SmartAnalystContentState extends State<SmartAnalystContent> {
  // Keep the current analysis-session conversation alive while the user moves
  // between dashboard sections. This store exists only in the app process.
  static final Map<String, _AnalystSessionSnapshot> _sessionSnapshots = {};

  late String _activeSessionId;
  late List<AnalystChatSession> _sessions;
  late List<AnalystChatMessage> _messages;
  late AnalystDataSourceContext _contextData;
  final Map<String, List<AnalystChatMessage>> _sessionMessages = {};
  final Map<String, String> _conversationIds = {};
  final Set<String> _streamingSessions = <String>{};
  double _conservatismLevel = 0.7;

  bool get _isStreaming => _streamingSessions.contains(_activeSessionId);

  Map<String, dynamic> get _analysis =>
      widget.analysisResult?.analysis ?? const <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _initializeForCurrentFile();
  }

  String _analysisFingerprint(BackendAnalysisResult? result) {
    if (result == null) return '';
    try {
      return jsonEncode({
        'file_id': result.fileId,
        'analysis': result.analysis,
      });
    } on Object {
      // A malformed/non-JSON result must not crash the chat widget lifecycle.
      return result.analysis.toString();
    }
  }

  String _snapshotKey({String? fileId, required String fileName}) {
    final normalizedId = fileId?.trim();
    return normalizedId == null || normalizedId.isEmpty
        ? 'unbound:$fileName'
        : 'file:$normalizedId';
  }

  void _saveSessionSnapshot({
    String? fileId,
    required String fileName,
    required String fingerprint,
  }) {
    if (fileId == null ||
        fileId.trim().isEmpty ||
        fingerprint.isEmpty ||
        _sessions.isEmpty ||
        !_sessionMessages.containsKey(_activeSessionId)) {
      return;
    }
    final key = _snapshotKey(fileId: fileId, fileName: fileName);
    _sessionSnapshots.remove(key);
    _sessionSnapshots[key] = _AnalystSessionSnapshot(
      analysisFingerprint: fingerprint,
      activeSessionId: _activeSessionId,
      sessions: List<AnalystChatSession>.from(_sessions),
      sessionMessages: {
        for (final entry in _sessionMessages.entries)
          entry.key: List<AnalystChatMessage>.from(entry.value),
      },
      conversationIds: Map<String, String>.from(_conversationIds),
      conservatismLevel: _conservatismLevel,
    );
    // Bound the in-memory history across files during one app run.
    while (_sessionSnapshots.length > 5) {
      _sessionSnapshots.remove(_sessionSnapshots.keys.first);
    }
  }

  @override
  void didUpdateWidget(covariant SmartAnalystContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    final fileChanged =
        oldWidget.fileId != widget.fileId ||
        oldWidget.fileName != widget.fileName;
    final analysisChanged =
        _analysisFingerprint(oldWidget.analysisResult) !=
        _analysisFingerprint(widget.analysisResult);
    if (fileChanged || analysisChanged) {
      _saveSessionSnapshot(
        fileId: oldWidget.fileId,
        fileName: oldWidget.fileName,
        fingerprint: _analysisFingerprint(oldWidget.analysisResult),
      );
      _initializeForCurrentFile();
    }
  }

  @override
  void dispose() {
    _saveSessionSnapshot(
      fileId: widget.fileId,
      fileName: widget.fileName,
      fingerprint: _analysisFingerprint(widget.analysisResult),
    );
    super.dispose();
  }

  int? _toInt(Object? value) => value is num ? value.toInt() : null;

  Map<String, dynamic> _mapOf(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  List<Map<String, dynamic>> _listOfMaps(Object? value) {
    if (value is! List) return const <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _newSessionId() => 'chat_${DateTime.now().microsecondsSinceEpoch}';

  String _newConversationId() => 'c_${DateTime.now().microsecondsSinceEpoch}';

  void _initializeForCurrentFile() {
    final analysis = _analysis;
    final dataset = _mapOf(analysis['dataset']);
    final dataQuality = _mapOf(analysis['data_quality']);
    final topProducts = _mapOf(analysis['top_products']);
    final recognized = _listOfMaps(analysis['recognized_columns']);
    final roles = recognized
        .map((item) => item['business_role']?.toString() ?? '')
        .where((role) => role.isNotEmpty)
        .toSet();
    final issueCount = _toInt(dataQuality['issue_types_count']);
    final hasAnalysis =
        widget.fileId != null &&
        widget.fileId!.trim().isNotEmpty &&
        analysis.isNotEmpty;

    final topics = <String>[];
    if (_mapOf(analysis['metrics'])['total_sales'] is Map &&
        _mapOf(_mapOf(analysis['metrics'])['total_sales'])['value'] != null) {
      topics.add('المبيعات');
    }
    if (roles.contains('product_name') || roles.contains('product_id')) {
      topics.add('المنتجات');
    }
    if (roles.contains('stock_quantity') ||
        _mapOf(analysis['stock_analysis']).isNotEmpty) {
      topics.add('المخزون');
    }
    if (_mapOf(analysis['sales_trend'])['available'] == true) {
      topics.add('الاتجاه الزمني للمبيعات');
    }
    if (roles.contains('customer')) topics.add('العملاء');
    if (roles.contains('supplier')) topics.add('الموردون');
    if (roles.contains('profit') ||
        roles.contains('total_cost') ||
        roles.contains('expense')) {
      topics.add('التكاليف والأرباح');
    }
    topics.add('جودة البيانات');

    _contextData = AnalystDataSourceContext(
      fileName: widget.fileName,
      status: hasAnalysis ? 'تم التحليل' : 'لا يوجد تحليل مرتبط',
      inspectedRows: hasAnalysis ? _toInt(dataset['rows']) : null,
      registeredItems: topProducts['available'] == true
          ? _listOfMaps(topProducts['items']).length
          : null,
      qualityScore: null,
      qualityLabel: issueCount == null
          ? 'غير متاحة'
          : issueCount == 0
          ? 'لم تُرصد ملاحظات'
          : 'عدد الملاحظات: $issueCount',
      availableTopics: topics,
    );

    final fingerprint = _analysisFingerprint(widget.analysisResult);
    final savedSnapshot =
        _sessionSnapshots[_snapshotKey(
          fileId: widget.fileId,
          fileName: widget.fileName,
        )];
    if (savedSnapshot != null &&
        savedSnapshot.analysisFingerprint == fingerprint &&
        savedSnapshot.sessionMessages.containsKey(
          savedSnapshot.activeSessionId,
        )) {
      _activeSessionId = savedSnapshot.activeSessionId;
      _sessions = List<AnalystChatSession>.from(savedSnapshot.sessions);
      _sessionMessages
        ..clear()
        ..addAll({
          for (final entry in savedSnapshot.sessionMessages.entries)
            entry.key: List<AnalystChatMessage>.from(entry.value),
        });
      _conversationIds
        ..clear()
        ..addAll(savedSnapshot.conversationIds);
      _messages = List<AnalystChatMessage>.from(
        _sessionMessages[_activeSessionId]!,
      );
      _conservatismLevel = savedSnapshot.conservatismLevel;
      _streamingSessions.clear();
      return;
    }

    _sessions = [];
    _sessionMessages.clear();
    _conversationIds.clear();
    _activeSessionId = _newSessionId();
    _conversationIds[_activeSessionId] = _newConversationId();
    _messages = [_buildWelcomeMessage()];
    _sessionMessages[_activeSessionId] = _messages;
    _sessions.add(
      AnalystChatSession(
        id: _activeSessionId,
        title: 'محادثة جديدة',
        fileName: widget.fileName,
        timestamp: 'الآن',
        icon: Icons.chat_bubble_outline_rounded,
        isActive: true,
        messageCount: 1,
      ),
    );
    _streamingSessions.clear();
  }

  AnalystChatMessage _buildWelcomeMessage() {
    final analysis = _analysis;
    final hasAnalysis =
        widget.fileId != null &&
        widget.fileId!.trim().isNotEmpty &&
        analysis.isNotEmpty;
    final metrics = _mapOf(analysis['metrics']);
    final products = _mapOf(analysis['top_products']);
    final trend = _mapOf(analysis['sales_trend']);
    final questions = <AnalystSuggestedQuestion>[];

    void addQuestion(String text, IconData icon, Color color) {
      questions.add(
        AnalystSuggestedQuestion(
          id: 'q_${questions.length + 1}',
          text: text,
          icon: icon,
          iconColor: color,
        ),
      );
    }

    if (metrics['total_sales'] is Map &&
        _mapOf(metrics['total_sales'])['value'] != null) {
      addQuestion(
        'كم إجمالي المبيعات في الملف؟',
        Icons.payments_outlined,
        SmartAnalystTheme.secondary,
      );
    }
    if (products['available'] == true) {
      addQuestion(
        'ما المنتجات الأعلى مبيعًا؟',
        Icons.trending_up_rounded,
        SmartAnalystTheme.secondary,
      );
    }
    if (trend['available'] == true) {
      addQuestion(
        'كيف تغيرت المبيعات عبر الوقت؟',
        Icons.show_chart_rounded,
        SmartAnalystTheme.primary,
      );
    }
    if (_mapOf(analysis['stock_analysis']).isNotEmpty) {
      addQuestion(
        'ما الذي تكشفه بيانات المخزون؟',
        Icons.inventory_2_outlined,
        SmartAnalystTheme.primary,
      );
    }
    addQuestion(
      'ما أبرز ملاحظات جودة البيانات؟',
      Icons.fact_check_outlined,
      SmartAnalystTheme.error,
    );

    return AnalystChatMessage(
      id: 'welcome_${_activeSessionId}',
      sender: AnalystMessageSender.ai,
      senderName: 'StockMind AI',
      timestamp: 'الآن',
      text: hasAnalysis
          ? 'مرحبًا بك. أصبحت نتائج تحليل ملف «${widget.fileName}» متاحة للمحادثة. اسألني عن الأرقام أو المنتجات أو المخزون، وسأستند إلى ما يثبته الملف فقط.'
          : 'مرحبًا بك في المحلل الذكي. لا توجد حاليًا نتيجة تحليل مرتبطة بهذه الشاشة؛ افتح المحادثة من لوحة الملف بعد اكتمال التحليل حتى أتمكن من الإجابة اعتمادًا على بياناته.',
      trustNotice: hasAnalysis
          ? 'سأجيب اعتمادًا على بيانات ملفك فقط. وإذا لم تتوفر معلومات كافية، سأخبرك بوضوح بدل التخمين.'
          : 'لن أقدم أرقامًا أو استنتاجات قبل ربط المحادثة بملف تم تحليله فعليًا.',
      suggestedQuestions: hasAnalysis ? questions : const [],
    );
  }

  void _storeCurrentMessages() {
    _sessionMessages[_activeSessionId] = List<AnalystChatMessage>.from(
      _messages,
    );
    _sessions = _sessions
        .map(
          (session) => session.id == _activeSessionId
              ? session.copyWith(messageCount: _messages.length)
              : session,
        )
        .toList();
  }

  void _selectSession(String id) {
    if (!_sessionMessages.containsKey(id)) return;
    setState(() {
      _activeSessionId = id;
      _messages = List<AnalystChatMessage>.from(_sessionMessages[id]!);
      _sessions = _sessions
          .map((session) => session.copyWith(isActive: session.id == id))
          .toList();
    });
  }

  Future<void> _onSendMessage(String text) async {
    final question = text.trim();
    if (question.isEmpty || _isStreaming) return;

    final requestSessionId = _activeSessionId;
    final requestConversationId = _conversationIds[requestSessionId]!;
    final userMessage = AnalystChatMessage(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      sender: AnalystMessageSender.user,
      senderName: 'أنت',
      timestamp: 'الآن',
      text: question,
    );

    setState(() {
      _messages.add(userMessage);
      _streamingSessions.add(requestSessionId);
      _storeCurrentMessages();
      if (_sessions.any(
        (session) =>
            session.id == _activeSessionId && session.title == 'محادثة جديدة',
      )) {
        _sessions = _sessions
            .map(
              (session) => session.id == _activeSessionId
                  ? session.copyWith(
                      title: question.length > 34
                          ? '${question.substring(0, 34)}…'
                          : question,
                    )
                  : session,
            )
            .toList();
      }
    });

    if (widget.fileId == null ||
        widget.fileId!.trim().isEmpty ||
        _analysis.isEmpty) {
      _appendAssistantMessage(
        AnalystChatMessage(
          id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
          sender: AnalystMessageSender.ai,
          senderName: 'StockMind AI',
          timestamp: 'الآن',
          answerTitle: 'لا توجد نتيجة تحليل مرتبطة',
          answerStatus: 'insufficient',
          text:
              'لا يمكنني الإجابة عن هذا السؤال لأن هذه المحادثة غير مرتبطة بملف تم تحليله في الباك إند. افتح المحلل الذكي من لوحة نتائج الملف بعد اكتمال التحليل.',
          transparencyNote:
              'لم أتمكن من الوصول إلى بيانات الملف المرتبطة بهذه المحادثة. افتح المحادثة من صفحة نتائج الملف بعد اكتمال التحليل.',
        ),
        sessionId: requestSessionId,
        expectedConversationId: requestConversationId,
      );
      return;
    }

    try {
      final response = await BackendApiService.sendChatMessage(
        fileId: widget.fileId!,
        conversationId: requestConversationId,
        message: question,
        conservatism: _conservatismLevel,
      );
      final answerMessage = AnalystChatMessage(
        id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
        sender: AnalystMessageSender.ai,
        senderName: 'StockMind AI',
        timestamp: 'الآن',
        answerTitle: response.title,
        answerStatus: response.status,
        text: response.answer,
        animateTyping: true,
        evidenceItems: response.evidence.map((item) {
          return AnalystEvidenceItem(
            id: item.id,
            label: item.label,
            value: _formatEvidenceValue(item.value),
            unit: item.unit,
            source: item.source,
            detail: item.detail,
          );
        }).toList(),
        transparencyNote:
            response.status == 'supported' || response.limitations.isEmpty
            ? null
            : response.limitations,
        recommendedAction:
            response.status == 'insufficient' || response.recommendation.isEmpty
            ? null
            : response.recommendation,
      );
      _appendAssistantMessage(
        answerMessage,
        sessionId: requestSessionId,
        expectedConversationId: requestConversationId,
      );
    } catch (error) {
      _appendAssistantMessage(
        AnalystChatMessage(
          id: 'ai_error_${DateTime.now().microsecondsSinceEpoch}',
          sender: AnalystMessageSender.ai,
          senderName: 'StockMind AI',
          timestamp: 'الآن',
          answerTitle: 'تعذر إكمال التحليل',
          answerStatus: 'error',
          text:
              'تعذر الحصول على إجابة الآن. تأكد من اتصال التطبيق بالخادم ثم حاول مرة أخرى.',
          transparencyNote: null,
        ),
        sessionId: requestSessionId,
        expectedConversationId: requestConversationId,
      );
    }
  }

  String _formatEvidenceValue(Object? value) {
    if (value == null) return 'غير متاح';
    if (value is num) {
      return NumberFormat('#,##0.##', 'en_US').format(value);
    }
    return value.toString();
  }

  void _appendAssistantMessage(
    AnalystChatMessage message, {
    String? sessionId,
    String? expectedConversationId,
  }) {
    if (!mounted) return;
    final targetSessionId = sessionId ?? _activeSessionId;
    if (!_sessionMessages.containsKey(targetSessionId)) return;
    if (expectedConversationId != null &&
        _conversationIds[targetSessionId] != expectedConversationId) {
      return; // A cleared/replaced conversation must not receive a stale reply.
    }
    setState(() {
      final targetMessages = _sessionMessages[targetSessionId]!;
      targetMessages.add(message);
      _streamingSessions.remove(targetSessionId);
      if (_activeSessionId == targetSessionId) {
        _messages = List<AnalystChatMessage>.from(targetMessages);
      }
      _sessions = _sessions
          .map(
            (session) => session.id == targetSessionId
                ? session.copyWith(messageCount: targetMessages.length)
                : session,
          )
          .toList();
    });
  }

  void _handleNewChat() {
    final newId = _newSessionId();
    setState(() {
      _activeSessionId = newId;
      _conversationIds[newId] = _newConversationId();
      _messages = [_buildWelcomeMessage()];
      _sessionMessages[newId] = _messages;
      _sessions = [
        AnalystChatSession(
          id: newId,
          title: 'محادثة جديدة',
          fileName: widget.fileName,
          timestamp: 'الآن',
          icon: Icons.chat_bubble_outline_rounded,
          isActive: true,
          messageCount: 1,
        ),
        ..._sessions.map((session) => session.copyWith(isActive: false)),
      ];
    });
  }

  void _handleClearCurrentSession() {
    setState(() {
      _conversationIds[_activeSessionId] = _newConversationId();
      _messages = [_buildWelcomeMessage()];
      _sessionMessages[_activeSessionId] = _messages;
      _streamingSessions.remove(_activeSessionId);
    });
  }

  void _handleRenameSession(String id) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: ui.TextDirection.rtl,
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
                foregroundColor: Colors.white,
              ),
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
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text(
            'هل أنت متأكد من رغبتك في حذف هذه الجلسة التحليلية؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _sessions.removeWhere((session) => session.id == id);
                  _sessionMessages.remove(id);
                  _conversationIds.remove(id);
                  _streamingSessions.remove(id);
                  if (_activeSessionId == id) {
                    if (_sessions.isNotEmpty) {
                      _activeSessionId = _sessions.first.id;
                      _messages = List<AnalystChatMessage>.from(
                        _sessionMessages[_activeSessionId] ??
                            const <AnalystChatMessage>[],
                      );
                    } else {
                      _activeSessionId = _newSessionId();
                      _conversationIds[_activeSessionId] = _newConversationId();
                      _messages = [_buildWelcomeMessage()];
                      _sessionMessages[_activeSessionId] = _messages;
                      _sessions = [
                        AnalystChatSession(
                          id: _activeSessionId,
                          title: 'محادثة جديدة',
                          fileName: widget.fileName,
                          timestamp: 'الآن',
                          icon: Icons.chat_bubble_outline_rounded,
                          isActive: true,
                          messageCount: 1,
                        ),
                      ];
                    }
                  }
                  _sessions = _sessions
                      .map(
                        (session) => session.copyWith(
                          isActive: session.id == _activeSessionId,
                        ),
                      )
                      .toList();
                });
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SmartAnalystTheme.error,
                foregroundColor: Colors.white,
              ),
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
          textDirection: ui.TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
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
        if (MediaQuery.of(context).size.width >= 720) _buildTopStatusBar(),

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
            'StockMind AI',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: SmartAnalystTheme.onSurface,
            ),
          ),
          const SizedBox(width: 6),
          const Text('/', style: TextStyle(color: SmartAnalystTheme.outline)),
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
              color: SmartAnalystTheme.secondaryContainer.withValues(
                alpha: 0.3,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: widget.fileId != null && _analysis.isNotEmpty
                        ? SmartAnalystTheme.secondary
                        : SmartAnalystTheme.outline,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  widget.fileId != null && _analysis.isNotEmpty
                      ? 'بيانات الملف مرتبطة'
                      : 'لا يوجد ملف محلل مرتبط',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: SmartAnalystTheme.onSurfaceVariant,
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
              'ذاكرة المحادثة: مؤقتة للجلسة',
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
              onSelectSession: _selectSession,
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
              onClearSession: _handleClearCurrentSession,
              onExportPdf: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'جاري تصدير محادثة المحلل كتقرير PDF...',
                    ),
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
                      'تم إرسال تنبيه لإضافة أعمدة التكاليف والخصومات المفقودة',
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: SmartAnalystTheme.primary,
                  ),
                );
              },
              onRetryExecution: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'جاري إعادة فحص ومزامنة ترميز الحقول الزمنية...',
                    ),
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
              onSelectSession: _selectSession,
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
              onClearSession: _handleClearCurrentSession,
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
        onClearSession: _handleClearCurrentSession,
        onSelectQuestion: (q) => _onSendMessage(q),
      ),
    );
  }
}
