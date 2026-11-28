import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:kosher_dart/kosher_dart.dart';
import 'package:path/path.dart' as p;

/// Replaces the selection instead of forcing every key to the end of the name.
void insertAtSelection(TextEditingController controller, String insertion) {
  final text = controller.text;
  final selection = controller.selection;
  final start = selection.isValid
      ? selection.start.clamp(0, text.length)
      : text.length;
  final end = selection.isValid
      ? selection.end.clamp(start, text.length)
      : start;
  controller.value = TextEditingValue(
    text: text.replaceRange(start, end, insertion),
    selection: TextSelection.collapsed(offset: start + insertion.length),
  );
}

void deleteBeforeSelection(TextEditingController controller) {
  final selection = controller.selection;
  if (selection.isValid && !selection.isCollapsed) {
    insertAtSelection(controller, '');
    return;
  }
  final text = controller.text;
  final end = selection.isValid
      ? selection.start.clamp(0, text.length)
      : text.length;
  if (end == 0) return;
  final previous = text.substring(0, end).characters.last;
  controller.value = TextEditingValue(
    text: text.replaceRange(end - previous.length, end, ''),
    selection: TextSelection.collapsed(offset: end - previous.length),
  );
}

/// A bare number means seconds; MM:SS and HH:MM:SS are accepted as well.
Duration parseTrimDuration(String value) {
  final input = value.trim();
  if (input.isEmpty) return Duration.zero;
  if (!RegExp(r'^\d+(?::\d{1,2}){0,2}$').hasMatch(input)) {
    throw const FormatException(
      'יש להזין שניות, דקות:שניות או שעות:דקות:שניות',
    );
  }
  final parts = input.split(':').map(int.parse).toList();
  if (parts.skip(1).any((value) => value >= 60)) {
    throw const FormatException(
      'שניות ודקות לאחר נקודתיים חייבות להיות קטנות מ־60',
    );
  }
  var seconds = 0;
  for (final part in parts) {
    seconds = seconds * 60 + part;
  }
  // A recording longer than a month is almost certainly a typing error.
  if (seconds > 31 * 24 * 60 * 60) {
    throw const FormatException('משך החיתוך גדול מדי');
  }
  return Duration(seconds: seconds);
}

String displayDuration(Duration duration) {
  final seconds = duration.inSeconds;
  final h = seconds ~/ 3600;
  final m = ((seconds ~/ 60) % 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h == 0 ? '$m:$s' : '$h:$m:$s';
}

class UploadDateTokens {
  final String hebrewDate;
  final String gregorianDate;
  final String dayAndParsha;
  final String hebrewYear;

  const UploadDateTokens({
    required this.hebrewDate,
    required this.gregorianDate,
    required this.dayAndParsha,
    required this.hebrewYear,
  });

  factory UploadDateTokens.forDate(DateTime date, {bool inIsrael = true}) {
    final calendar = JewishCalendar.fromDateTime(date)..inIsrael = inIsrael;
    final formatter = HebrewDateFormatter()
      ..hebrewFormat = true
      ..longWeekFormat = false;
    final parsha = formatter.formatWeeklyParsha(calendar);
    final day = calendar.getDayOfWeek() == 7
        ? 'שבת'
        : formatter.formatDayOfWeek(calendar);
    return UploadDateTokens(
      hebrewDate:
          '${formatter.formatHebrewNumber(calendar.getJewishDayOfMonth())} ${formatter.formatMonth(calendar)}',
      gregorianDate:
          '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
      dayAndParsha: parsha.isEmpty ? day : '$day $parsha',
      hebrewYear: formatter.formatHebrewNumber(calendar.getJewishYear()),
    );
  }
}

int nextLectureNumber(Iterable<FileSystemEntity> entries) {
  var highest = 0;
  for (final file in entries.whereType<File>()) {
    final match = RegExp(
      r'^(\d+)(?:\s|[-_.]|$)',
    ).firstMatch(p.basenameWithoutExtension(file.path));
    final number = match == null ? null : int.tryParse(match.group(1)!);
    if (number != null && number > highest) highest = number;
  }
  return highest + 1;
}
