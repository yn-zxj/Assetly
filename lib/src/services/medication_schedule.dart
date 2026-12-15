import '../data/models.dart';

/// State of a single scheduled medication slot for a given calendar day.
enum DoseSlotState { upcoming, overdue, taken, skipped }

/// Resolved status for one `(medicine, slotTime)` occurrence on a day.
class DoseSlotStatus {
  const DoseSlotStatus({
    required this.medicine,
    required this.slotTime,
    required this.scheduledAt,
    required this.state,
    this.overdueBy = Duration.zero,
  });

  final Medicine medicine;
  final String slotTime;
  final DateTime scheduledAt;
  final DoseSlotState state;
  final Duration overdueBy;

  bool get isOverdue => state == DoseSlotState.overdue;
  bool get isHandled =>
      state == DoseSlotState.taken || state == DoseSlotState.skipped;

  /// Stable daily key used to avoid re-prompting dismissed items in the same
  /// session and to coordinate cloud push deduplication.
  String get dailyKey =>
      '${medicine.id}|${formatIsoDate(scheduledAt)}|$slotTime';

  String get overdueLabel {
    final minutes = overdueBy.inMinutes;
    if (minutes <= 0) return '刚过服药时间';
    if (minutes < 60) return '已超时 $minutes 分钟';
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (rem == 0) return '已超时 $hours 小时';
    return '已超时 $hours 小时 $rem 分钟';
  }
}

/// Formats a local [DateTime] as `yyyy-MM-dd`.
String formatIsoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Parses an `HH:mm` clock slot string into `(hour, minute)`.
(int, int)? parseClockSlot(String raw) {
  final parts = raw.trim().split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0].trim());
  final minute = int.tryParse(parts[1].trim());
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return (hour, minute);
}

/// Normalizes a clock slot to `HH:mm`, returning `null` if invalid.
String? normalizeClockSlot(String raw) {
  final parsed = parseClockSlot(raw);
  if (parsed == null) return null;
  return '${parsed.$1.toString().padLeft(2, '0')}:'
      '${parsed.$2.toString().padLeft(2, '0')}';
}

DateTime? _parseLocalDate(String raw) {
  final trimmed = raw.trim();
  if (trimmed.length < 10) return null;
  final parsed = DateTime.tryParse(trimmed.substring(0, 10));
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

List<int> parseWeekDays(String raw) => raw
    .split(',')
    .map((e) => int.tryParse(e.trim()))
    .whereType<int>()
    .toList();

/// Returns whether [medicine] has a scheduled dose on the calendar day of
/// [date], matching the native Android scheduler's frequency and date bounds.
bool isMedicineScheduledOnDate(Medicine medicine, DateTime date) {
  if (!medicine.isTaking || medicine.slots.isEmpty) return false;
  if (medicine.frequencyType == 'as_needed') return false;

  final day = DateTime(date.year, date.month, date.day);
  final startDate = _parseLocalDate(medicine.durationStart);
  final endDate = _parseLocalDate(medicine.durationEnd);
  if (startDate != null && day.isBefore(startDate)) return false;
  if (endDate != null && day.isAfter(endDate)) return false;

  return switch (medicine.frequencyType) {
    'weekly' => () {
      final days = parseWeekDays(medicine.weekDays);
      if (days.isEmpty) return true;
      final dow = day.weekday; // Monday = 1 .. Sunday = 7
      return days.contains(dow) || (dow == DateTime.sunday && days.contains(0));
    }(),
    'interval' => () {
      final step = medicine.frequencyDays < 1 ? 1 : medicine.frequencyDays;
      if (startDate == null || step == 1) return true;
      final diff = day.difference(startDate).inDays;
      return diff >= 0 && diff % step == 0;
    }(),
    'as_needed' => false,
    _ => true,
  };
}

/// Resolves every slot of [medicine] for the calendar day of [now], matching
/// both slot-scoped and legacy unscoped logs from [todayLogs].
List<DoseSlotStatus> resolveMedicineSlotStatuses(
  Medicine medicine,
  List<MedicationLog> todayLogs, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  if (!isMedicineScheduledOnDate(medicine, reference)) return const [];

  final day = DateTime(reference.year, reference.month, reference.day);
  final slotEntries = <(String, DateTime)>[];
  final seenSlots = <String>{};
  for (final raw in medicine.slots) {
    final parsed = parseClockSlot(raw);
    if (parsed == null) continue;
    final normalized =
        '${parsed.$1.toString().padLeft(2, '0')}:'
        '${parsed.$2.toString().padLeft(2, '0')}';
    if (!seenSlots.add(normalized)) continue;
    slotEntries.add((
      normalized,
      DateTime(day.year, day.month, day.day, parsed.$1, parsed.$2),
    ));
  }
  slotEntries.sort((a, b) => a.$2.compareTo(b.$2));
  if (slotEntries.isEmpty) return const [];

  final referenceDate = formatIsoDate(reference);
  final medLogs = todayLogs.where((log) {
    if (log.medicineId != medicine.id) return false;
    final takenAt = log.takenAt.trim();
    if (takenAt.length < 10) return false;
    return takenAt.substring(0, 10) == referenceDate;
  });
  final explicitState = <String, DoseSlotState>{};
  final unscopedTakenTimes = <DateTime>[];

  for (final log in medLogs) {
    final normalizedSlot = normalizeClockSlot(log.scheduledAt);
    final status = log.status == 'skipped'
        ? DoseSlotState.skipped
        : DoseSlotState.taken;
    if (normalizedSlot != null && seenSlots.contains(normalizedSlot)) {
      // 'taken' wins over 'skipped' if both ever exist for the same slot.
      if (explicitState[normalizedSlot] != DoseSlotState.taken) {
        explicitState[normalizedSlot] = status;
      }
    } else if (log.scheduledAt.trim().isEmpty && log.status == 'taken') {
      unscopedTakenTimes.add(DateTime.tryParse(log.takenAt) ?? reference);
    }
  }

  // Match legacy / notification logs that didn't carry a specific slot time.
  unscopedTakenTimes.sort();
  final resolvedStates = <String, DoseSlotState>{...explicitState};
  for (final takenAt in unscopedTakenTimes) {
    String? matchedSlot;
    for (final entry in slotEntries) {
      if (resolvedStates.containsKey(entry.$1)) continue;
      if (!entry.$2.isAfter(takenAt)) {
        matchedSlot = entry.$1;
        break;
      }
    }
    matchedSlot ??= slotEntries
        .where((entry) => !resolvedStates.containsKey(entry.$1))
        .map((entry) => entry.$1)
        .firstOrNull;
    if (matchedSlot != null) {
      resolvedStates[matchedSlot] = DoseSlotState.taken;
    }
  }

  // Avoid flagging slots that occurred before the medicine was even created.
  final createdAt = DateTime.tryParse(medicine.createdAt);
  final createdFloor = createdAt?.subtract(const Duration(minutes: 1));

  final statuses = <DoseSlotStatus>[];
  for (final (slotTime, scheduledAt) in slotEntries) {
    final recorded = resolvedStates[slotTime];
    if (recorded != null) {
      statuses.add(
        DoseSlotStatus(
          medicine: medicine,
          slotTime: slotTime,
          scheduledAt: scheduledAt,
          state: recorded,
        ),
      );
      continue;
    }
    final isPast = reference.isAfter(scheduledAt);
    final existedBeforeSlot =
        createdFloor == null || !scheduledAt.isBefore(createdFloor);
    if (isPast && existedBeforeSlot) {
      statuses.add(
        DoseSlotStatus(
          medicine: medicine,
          slotTime: slotTime,
          scheduledAt: scheduledAt,
          state: DoseSlotState.overdue,
          overdueBy: reference.difference(scheduledAt),
        ),
      );
    } else {
      statuses.add(
        DoseSlotStatus(
          medicine: medicine,
          slotTime: slotTime,
          scheduledAt: scheduledAt,
          state: DoseSlotState.upcoming,
        ),
      );
    }
  }
  return statuses;
}

/// Computes all overdue (missed) medication slots for the calendar day of [now].
List<DoseSlotStatus> computeMissedDoses(
  List<Medicine> medicines,
  List<MedicationLog> todayLogs, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  final missed = <DoseSlotStatus>[];
  for (final medicine in medicines) {
    final statuses = resolveMedicineSlotStatuses(
      medicine,
      todayLogs,
      now: reference,
    );
    for (final status in statuses) {
      if (status.isOverdue) missed.add(status);
    }
  }
  missed.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  return missed;
}

/// Picks the most relevant unhandled slot for a one-tap check-in button:
/// earliest overdue slot first, otherwise earliest upcoming slot.
DoseSlotStatus? nextActionableSlot(
  Medicine medicine,
  List<MedicationLog> todayLogs, {
  DateTime? now,
}) {
  final statuses = resolveMedicineSlotStatuses(medicine, todayLogs, now: now);
  final overdue = statuses.where((s) => s.isOverdue).firstOrNull;
  if (overdue != null) return overdue;
  return statuses.where((s) => s.state == DoseSlotState.upcoming).firstOrNull;
}

/// Returns true when every scheduled slot of [medicine] today has been handled
/// (or at least one dose was recorded for unslotted/as-needed medicines).
bool isMedicineCompletedToday(
  Medicine medicine,
  List<MedicationLog> todayLogs, {
  DateTime? now,
}) {
  final statuses = resolveMedicineSlotStatuses(medicine, todayLogs, now: now);
  if (statuses.isNotEmpty) {
    return statuses.every((s) => s.isHandled);
  }
  final referenceDate = formatIsoDate(now ?? DateTime.now());
  return todayLogs.any((log) {
    if (log.medicineId != medicine.id || log.status != 'taken') return false;
    final takenAt = log.takenAt.trim();
    return takenAt.length >= 10 && takenAt.substring(0, 10) == referenceDate;
  });
}
