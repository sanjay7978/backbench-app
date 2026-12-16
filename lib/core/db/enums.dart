// Stored in SQLite as the enum's name (textEnum), so don't rename values
// without a migration.
enum PeriodKind { exam, pause }

enum MediaSource { camera, screenshot, whatsapp, shared, inApp }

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
}

enum AssignSource { time, code, text, user }

enum MediaStatus { auto, inbox, ignored }

enum DeadlineKind { quiz, da, presentation, lab, exam, other }

enum DeadlineSource { manual, screenshot, classSpace }
