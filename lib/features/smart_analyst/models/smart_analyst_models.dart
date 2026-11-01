import 'package:flutter/material.dart';

/// Represents a chat conversation session in the Smart Analyst history.
class AnalystChatSession {
  final String id;
  final String title;
  final String fileName;
  final String timestamp;
  final IconData icon;
  final bool isActive;
  final int messageCount;

  const AnalystChatSession({
    required this.id,
    required this.title,
    required this.fileName,
    required this.timestamp,
    required this.icon,
    this.isActive = false,
    this.messageCount = 2,
  });

  AnalystChatSession copyWith({
    String? id,
    String? title,
    String? fileName,
    String? timestamp,
    IconData? icon,
    bool? isActive,
    int? messageCount,
  }) {
    return AnalystChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      fileName: fileName ?? this.fileName,
      timestamp: timestamp ?? this.timestamp,
      icon: icon ?? this.icon,
      isActive: isActive ?? this.isActive,
      messageCount: messageCount ?? this.messageCount,
    );
  }
}

/// Sender type for a chat message.
enum AnalystMessageSender {
  ai,
  user,
}

/// Suggested question card data.
class AnalystSuggestedQuestion {
  final String id;
  final String text;
  final IconData icon;
  final Color iconColor;

  const AnalystSuggestedQuestion({
    required this.id,
    required this.text,
    required this.icon,
    required this.iconColor,
  });
}

/// Statistical period comparison data.
class EvidencePeriodData {
  final String label;
  final String revenue;
  final String unitsSold;
  final bool isBaseline;

  const EvidencePeriodData({
    required this.label,
    required this.revenue,
    required this.unitsSold,
    this.isBaseline = false,
  });
}

/// Evidence comparison details for structured AI responses.
class EvidenceComparison {
  final EvidencePeriodData previousPeriod;
  final EvidencePeriodData currentPeriod;
  final String diffRevenue;
  final String diffPercentage;
  final String revenueGap;
  final double currentPeriodPercentage; // e.g. 85.8

  const EvidenceComparison({
    required this.previousPeriod,
    required this.currentPeriod,
    required this.diffRevenue,
    required this.diffPercentage,
    required this.revenueGap,
    this.currentPeriodPercentage = 85.8,
  });
}

/// Metadata trace for answers.
class AnalystMetadataTrace {
  final String traceId;
  final String fileName;
  final String sheetName;
  final String metricFormula;
  final List<String> columnsUsed;

  const AnalystMetadataTrace({
    required this.traceId,
    required this.fileName,
    required this.sheetName,
    required this.metricFormula,
    required this.columnsUsed,
  });
}

/// A verified fact from the current file, displayed as a supporting evidence card.
class AnalystEvidenceItem {
  final String id;
  final String label;
  final String value;
  final String unit;
  final String source;
  final String detail;

  const AnalystEvidenceItem({
    required this.id,
    required this.label,
    required this.value,
    this.unit = '',
    this.source = '',
    this.detail = '',
  });
}

/// Complete chat message entity.
class AnalystChatMessage {
  final String id;
  final AnalystMessageSender sender;
  final String senderName;
  final String timestamp;
  final String text;
  final String? answerTitle;
  final String? answerStatus;
  final List<AnalystEvidenceItem> evidenceItems;
  final String? trustNotice;
  final List<AnalystSuggestedQuestion>? suggestedQuestions;
  final EvidenceComparison? evidenceComparison;
  final String? transparencyNote;
  final String? recommendedAction;
  final AnalystMetadataTrace? metadataTrace;
  final String? sqlQuery;
  final bool isStreaming;
  final bool animateTyping;
  final bool? isHelpful;

  const AnalystChatMessage({
    required this.id,
    required this.sender,
    required this.senderName,
    required this.timestamp,
    required this.text,
    this.answerTitle,
    this.answerStatus,
    this.evidenceItems = const <AnalystEvidenceItem>[],
    this.trustNotice,
    this.suggestedQuestions,
    this.evidenceComparison,
    this.transparencyNote,
    this.recommendedAction,
    this.metadataTrace,
    this.sqlQuery,
    this.isStreaming = false,
    this.animateTyping = false,
    this.isHelpful,
  });

  AnalystChatMessage copyWith({
    String? id,
    AnalystMessageSender? sender,
    String? senderName,
    String? timestamp,
    String? text,
    String? answerTitle,
    String? answerStatus,
    List<AnalystEvidenceItem>? evidenceItems,
    String? trustNotice,
    List<AnalystSuggestedQuestion>? suggestedQuestions,
    EvidenceComparison? evidenceComparison,
    String? transparencyNote,
    String? recommendedAction,
    AnalystMetadataTrace? metadataTrace,
    String? sqlQuery,
    bool? isStreaming,
    bool? animateTyping,
    bool? isHelpful,
  }) {
    return AnalystChatMessage(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      senderName: senderName ?? this.senderName,
      timestamp: timestamp ?? this.timestamp,
      text: text ?? this.text,
      answerTitle: answerTitle ?? this.answerTitle,
      answerStatus: answerStatus ?? this.answerStatus,
      evidenceItems: evidenceItems ?? this.evidenceItems,
      trustNotice: trustNotice ?? this.trustNotice,
      suggestedQuestions: suggestedQuestions ?? this.suggestedQuestions,
      evidenceComparison: evidenceComparison ?? this.evidenceComparison,
      transparencyNote: transparencyNote ?? this.transparencyNote,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      metadataTrace: metadataTrace ?? this.metadataTrace,
      sqlQuery: sqlQuery ?? this.sqlQuery,
      isStreaming: isStreaming ?? this.isStreaming,
      animateTyping: animateTyping ?? this.animateTyping,
      isHelpful: isHelpful ?? this.isHelpful,
    );
  }
}

/// Data source context specifications.
class AnalystDataSourceContext {
  final String fileName;
  final String status;
  final int? inspectedRows;
  final int? registeredItems;
  final int? qualityScore;
  final String qualityLabel;
  final List<String> availableTopics;

  const AnalystDataSourceContext({
    required this.fileName,
    required this.status,
    required this.inspectedRows,
    required this.registeredItems,
    required this.qualityScore,
    required this.qualityLabel,
    required this.availableTopics,
  });
}

/// Standard response states (insufficient data, error recovery, etc.).
class AnalystSystemStateExample {
  final String title;
  final String description;
  final String statusCode;
  final String actionLabel;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;

  const AnalystSystemStateExample({
    required this.title,
    required this.description,
    required this.statusCode,
    required this.actionLabel,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });
}

