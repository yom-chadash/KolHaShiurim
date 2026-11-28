import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/features/user_panel/utils/upload_metadata.dart';

void main() {
  test(
    'screen keyboard inserts into Hebrew text without moving existing suffix',
    () {
      final controller = TextEditingController(text: 'שיעור על שבת')
        ..selection = const TextSelection.collapsed(offset: 6);
      insertAtSelection(controller, 'חדש ');
      expect(controller.text, 'שיעור חדש על שבת');
      expect(controller.selection.baseOffset, 10);
      controller.dispose();
    },
  );

  test(
    'replacement respects reversed selections and invalid cursor appends',
    () {
      final controller = TextEditingController(text: 'abcdef')
        ..selection = const TextSelection(baseOffset: 5, extentOffset: 2);
      insertAtSelection(controller, 'אב');
      expect(controller.text, 'abאבf');
      controller.selection = const TextSelection.collapsed(offset: -1);
      insertAtSelection(controller, '!');
      expect(controller.text, 'abאבf!');
      controller.dispose();
    },
  );

  test('backspace deletes selected text or one grapheme before the caret', () {
    final controller = TextEditingController(text: 'א👨‍👩‍👧‍👦ב');
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length - 1,
    );
    deleteBeforeSelection(controller);
    expect(controller.text, 'אב');
    expect(controller.selection.baseOffset, 1);
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 2);
    deleteBeforeSelection(controller);
    expect(controller.text, '');
    controller.dispose();
  });

  test('trim times accept seconds and mixed hour/minute/second values', () {
    expect(parseTrimDuration(''), Duration.zero);
    expect(parseTrimDuration('90'), const Duration(seconds: 90));
    expect(
      parseTrimDuration(' 12:35 '),
      const Duration(minutes: 12, seconds: 35),
    );
    expect(
      parseTrimDuration('1:02:03'),
      const Duration(hours: 1, minutes: 2, seconds: 3),
    );
    for (final invalid in ['-5', '1:99', '0:60:01', '1.5', '1:2:3:4', 'abc']) {
      expect(
        () => parseTrimDuration(invalid),
        throwsFormatException,
        reason: invalid,
      );
    }
  });

  test('date tokens change with chosen date and never add a rabbi name', () {
    final first = UploadDateTokens.forDate(DateTime(2026, 9, 12));
    final next = UploadDateTokens.forDate(DateTime(2026, 9, 13));
    expect(first.gregorianDate, '12.09.2026');
    expect(first.hebrewDate, contains('תשרי'));
    expect(
      first.hebrewYear.replaceAll('״', '').replaceAll('"', ''),
      contains('תשפז'),
    );
    expect(next.hebrewDate, isNot(first.hebrewDate));
    expect(first.dayAndParsha, startsWith('שבת'));
    expect(first.hebrewDate, isNot(contains(first.hebrewYear)));
  });

  test('next lecture number uses file prefixes and ignores directories', () {
    expect(
      nextLectureNumber([
        File('/safe/04 - סוגיה.wav'),
        File('/safe/33 שבת.mp3'),
        File('/safe/27.pdf'),
        File('/safe/100abc.wav'),
        Directory('/safe/999 - folder'),
      ]),
      34,
    );
    expect(nextLectureNumber([]), 1);
  });
}
