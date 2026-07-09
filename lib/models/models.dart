// ============================================================
// models.dart — Data models for the College AI Assistant
// ============================================================

enum AppLanguage { english, tamil, hindi, telugu }

// ── Chat Message ─────────────────────────────────────────────
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;       // true = student, false = AI
  final DateTime timestamp;
  final bool isTyping;     // Typing animation placeholder

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isTyping = false,
  });

  ChatMessage copyWith({
    String? text,
    bool? isTyping,
  }) =>
      ChatMessage(
        id: id,
        text: text ?? this.text,
        isUser: isUser,
        timestamp: timestamp,
        isTyping: isTyping ?? this.isTyping,
      );
}

// ── PDF Document ─────────────────────────────────────────────
class PdfDocument {
  final String id;
  final String title;
  final String category;
  final String description;
  final String previewText;  // Extracted text snippet
  final String fileSize;
  final DateTime uploadedAt;
  final String iconEmoji;    // Category visual shorthand

  const PdfDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.previewText,
    required this.fileSize,
    required this.uploadedAt,
    required this.iconEmoji,
  });
}

// ── PDF Category ─────────────────────────────────────────────
class PdfCategory {
  final String name;
  final String emoji;
  final int count;

  const PdfCategory({
    required this.name,
    required this.emoji,
    required this.count,
  });
}

// ── College Update / Announcement ────────────────────────────
class CollegeUpdate {
  final String id;
  final String title;
  final String body;
  final String tag;         // e.g. "Exam", "Event", "Notice"
  final DateTime date;
  final bool isUrgent;

  const CollegeUpdate({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.date,
    this.isUrgent = false,
  });
}

// ── Quick Access Item ─────────────────────────────────────────
class QuickAccessItem {
  final String label;
  final String emoji;
  final String route;

  const QuickAccessItem({
    required this.label,
    required this.emoji,
    required this.route,
  });
}

// ── Analytics Stat (Admin) ───────────────────────────────────
class AnalyticsStat {
  final String label;
  final String value;
  final String change;    // e.g. "+12%"
  final bool isPositive;
  final String emoji;

  const AnalyticsStat({
    required this.label,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.emoji,
  });
}