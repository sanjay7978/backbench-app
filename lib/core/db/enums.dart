// Stored in SQLite as the enum's name (textEnum), so don't rename values
// without a migration.
enum PeriodKind {
  exam,
  pause,

  /// Academic-calendar holiday; camera photos inside it are excluded
  /// (R-D2.3). Added in schema v3 (text enum, no migration needed).
  holiday,
}

/// Who a period belongs to: the academic calendar or the user's own leave
/// (R-D2.7). Stored in `periods.scope`.
enum PeriodScope { academic, personal }

enum MediaSource {
  camera,
  screenshot,
  whatsapp,
  shared,
  inApp,
  // Added with the R-B rules (text enum, no migration needed).
  download,
  otherChat, // Telegram / Signal / Instagram / Snapchat
  other,
}

enum DocType {
  board,
  slide,
  syllabus,
  rubric,
  schedule,
  importantTopics,
  notes,
  announcement,
  other,
  // Added with the R-J rules (text enum, no migration needed).
  question,
  document,
}

enum AssignSource {
  time,
  code,
  text,
  user,

  /// A scan rule decided without a class signal (excluded, pending, quality,
  /// duplicate). Text enum: no migration needed.
  rule,
}

// pending = screenshot/WhatsApp image waiting for OCR sorting (M3).
// user, general, duplicate, excluded: see SORTING_RULES.md section 0 (v3).
enum MediaStatus {
  auto,
  inbox,
  ignored,
  pending,
  user,
  general,
  duplicate,
  excluded,
}

// review added in M4 (text enum, no migration needed).
enum DeadlineKind { quiz, da, presentation, lab, exam, other, review }

enum DeadlineSource { manual, screenshot, classSpace }
