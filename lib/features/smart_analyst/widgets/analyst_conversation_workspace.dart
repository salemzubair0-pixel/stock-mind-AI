import 'package:flutter/material.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';
import 'analyst_message_cards.dart';

/// Center Column: Main Active Conversation Workspace
class AnalystConversationWorkspace extends StatefulWidget {
  final List<AnalystChatMessage> messages;
  final String activeFileName;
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

  void _keepConversationAtBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      final distanceFromBottom = position.maxScrollExtent - position.pixels;
      if (distanceFromBottom <= 160) {
        _scrollController.jumpTo(position.maxScrollExtent);
      }
    });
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
                    const Text(
                      ' • ',
                      style: TextStyle(color: SmartAnalystTheme.outline),
                    ),
                    Text(
                      widget.activeFileName,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: SmartAnalystTheme.onSurface,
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
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 15,
                  color: SmartAnalystTheme.primary,
                ),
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
                    key: ValueKey(message.id),
                    message: message,
                    onTypingUpdate: _keepConversationAtBottom,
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
                        enabled: !widget.isStreaming,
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
                          onPressed: widget.isStreaming ? null : widget.onChangeSource,
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: widget.isStreaming ? null : _handleSend,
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
                    'StockMind AI',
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
