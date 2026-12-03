import 'package:flutter/material.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';

/// Conversation History Sidebar (Right column in RTL 3-column workspace)
class AnalystChatHistorySidebar extends StatefulWidget {
  final List<AnalystChatSession> sessions;
  final String activeSessionId;
  final ValueChanged<String> onSelectSession;
  final VoidCallback onNewChat;
  final ValueChanged<String>? onRenameSession;
  final ValueChanged<String>? onDeleteSession;
  final TextEditingController? searchController;

  const AnalystChatHistorySidebar({
    super.key,
    required this.sessions,
    required this.activeSessionId,
    required this.onSelectSession,
    required this.onNewChat,
    this.onRenameSession,
    this.onDeleteSession,
    this.searchController,
  });

  @override
  State<AnalystChatHistorySidebar> createState() =>
      _AnalystChatHistorySidebarState();
}

class _AnalystChatHistorySidebarState extends State<AnalystChatHistorySidebar> {
  TextEditingController? _internalSearchController;

  TextEditingController get _effectiveSearchController =>
      widget.searchController ?? _internalSearchController!;

  @override
  void initState() {
    super.initState();
    if (widget.searchController == null) {
      _internalSearchController = TextEditingController();
    }
    _effectiveSearchController.addListener(_onSearchChanged);
  }

  @override
  void didUpdateWidget(covariant AnalystChatHistorySidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchController != widget.searchController) {
      (oldWidget.searchController ?? _internalSearchController)
          ?.removeListener(_onSearchChanged);
      if (widget.searchController == null && _internalSearchController == null) {
        _internalSearchController = TextEditingController();
      } else if (widget.searchController != null) {
        _internalSearchController?.dispose();
        _internalSearchController = null;
      }
      _effectiveSearchController.addListener(_onSearchChanged);
    }
  }

  @override
  void dispose() {
    _effectiveSearchController.removeListener(_onSearchChanged);
    _internalSearchController?.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sessions = widget.sessions;
    final query = _effectiveSearchController.text.trim().toLowerCase();
    final filteredSessions = query.isEmpty
        ? sessions
        : sessions
              .where(
                (s) =>
                    s.title.toLowerCase().contains(query) ||
                    s.fileName.toLowerCase().contains(query),
              )
              .toList(growable: false);

    final activeSession = sessions.firstWhere(
      (s) => s.id == widget.activeSessionId,
      orElse: () => sessions.isNotEmpty
          ? sessions.first
          : const AnalystChatSession(
              id: 'chat_1',
              title: 'تحليل تراجع المبيعات',
              fileName: 'مبيعات_سبتمبر.xlsx',
              timestamp: 'اليوم، 11:20 ص',
              icon: Icons.trending_down,
            ),
    );

    return Container(
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: SmartAnalystTheme.cardShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Sidebar Header & Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(
                      Icons.forum_outlined,
                      color: SmartAnalystTheme.primary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'المحادثات السابقة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: SmartAnalystTheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SmartAnalystTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${sessions.length} نشطة',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: SmartAnalystTheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2. New Chat Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onNewChat,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                decoration: BoxDecoration(
                  color: SmartAnalystTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: SmartAnalystTheme.buttonShadow,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.add_comment_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '+ محادثة جديدة',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 3. Search in conversations
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: SmartAnalystTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: _effectiveSearchController,
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'ابحث في سجل المحادثات...',
                hintStyle: const TextStyle(
                  fontSize: 11.5,
                  color: SmartAnalystTheme.outline,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 18,
                  color: SmartAnalystTheme.outline,
                ),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16),
                        color: SmartAnalystTheme.outline,
                        onPressed: () => _effectiveSearchController.clear(),
                        tooltip: 'مسح البحث',
                      ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 9),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Chat List
          Expanded(
            child: filteredSessions.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد محادثات مطابقة للبحث',
                      style: TextStyle(
                        fontSize: 12,
                        color: SmartAnalystTheme.outline,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: filteredSessions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
                      final isActive = session.id == widget.activeSessionId;
                      return _buildChatSessionItem(context, session, isActive);
                    },
                  ),
          ),
          const SizedBox(height: 10),

          // 5. Selected Session Actions Drawer
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: SmartAnalystTheme.surfaceContainerLow.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Expanded(
                      child: Text(
                        'إجراءات الجلسة المحددة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: SmartAnalystTheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.settings_outlined,
                      size: 15,
                      color: SmartAnalystTheme.outline,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () =>
                            widget.onRenameSession?.call(activeSession.id),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: SmartAnalystTheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.edit_outlined,
                                  size: 13,
                                  color: SmartAnalystTheme.onSurface,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'إعادة تسمية',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: SmartAnalystTheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () =>
                            widget.onDeleteSession?.call(activeSession.id),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: SmartAnalystTheme.errorContainer.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.delete_outline,
                                  size: 13,
                                  color: SmartAnalystTheme.onErrorContainer,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'حذف الجلسة',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: SmartAnalystTheme.onErrorContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 6. Sidebar Footer Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(
                      Icons.cloud_done_outlined,
                      size: 15,
                      color: SmartAnalystTheme.secondary,
                    ),
                    SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'متزامن مع الخادم المشفر',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: SmartAnalystTheme.outline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${sessions.length} محفوظات',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: SmartAnalystTheme.outline,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatSessionItem(
    BuildContext context,
    AnalystChatSession session,
    bool isActive,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onSelectSession(session.id),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? SmartAnalystTheme.surfaceContainerLow
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? const Border(
                    right: BorderSide(
                      color: SmartAnalystTheme.primary,
                      width: 4,
                    ),
                  )
                : null,
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    session.icon,
                    size: 18,
                    color: isActive
                        ? SmartAnalystTheme.primary
                        : SmartAnalystTheme.outline,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                        color: isActive
                            ? SmartAnalystTheme.onSurface
                            : SmartAnalystTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert,
                      size: 16,
                      color: SmartAnalystTheme.outline,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 120),
                    onSelected: (val) {
                      if (val == 'rename') {
                        widget.onRenameSession?.call(session.id);
                      } else if (val == 'delete') {
                        widget.onDeleteSession?.call(session.id);
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: 'rename',
                        child: Text('إعادة تسمية', style: TextStyle(fontSize: 12)),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'حذف الجلسة',
                          style: TextStyle(
                            fontSize: 12,
                            color: SmartAnalystTheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      session.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SmartAnalystTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    session.timestamp,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                      color: isActive
                          ? SmartAnalystTheme.primary
                          : SmartAnalystTheme.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
