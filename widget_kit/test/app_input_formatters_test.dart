import 'package:flutter_test/flutter_test.dart';
import 'package:widget_kit/widget_kit.dart';

void main() {
  group('InputFormatterMessages', () {
    test('resolves Arabic locale variants', () {
      expect(
        InputFormatterMessages.fromLanguageCode('ar_EG'),
        same(InputFormatterMessages.arabic),
      );
      expect(
        InputFormatterMessages.fromLanguageCode('ar-SA'),
        same(InputFormatterMessages.arabic),
      );
    });

    test('falls back to English for other locales', () {
      expect(
        InputFormatterMessages.fromLanguageCode('en_US'),
        same(InputFormatterMessages.english),
      );
      expect(
        InputFormatterMessages.fromLanguageCode('fr'),
        same(InputFormatterMessages.english),
      );
    });
  });

  group('AppInputFormatters localization', () {
    test('uses Arabic preset', () {
      String? error;
      final formatter = AppInputFormatters.numbersOnly(
        messages: InputFormatterMessages.arabic,
        onError: (message) => error = message,
      ).single;

      formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: 'a'),
      );

      expect(error, InputFormatterMessages.arabic.numbersOnly);
    });

    test('uses custom project-independent messages', () {
      String? error;
      const messages = InputFormatterMessages(
        lettersAndSpacesOnly: 'letters',
        arabicLettersOnly: 'arabic',
        englishLettersOnly: 'english',
        numbersOnly: 'custom numbers',
        numbersAndDecimalOnly: 'decimal',
        invalidPhoneFormat: 'phone',
        invalidEmailFormat: 'email',
        emailCannotStartWithNumber: 'email start',
        spacesNotAllowed: 'spaces',
        specialCharsNotAllowed: 'special',
        alphanumericWithUnderscoreAndDash: 'username',
        dateFormat: 'date',
        maxLengthExceeded: _customMaxLength,
        invalidNationalAddress: 'national address',
      );
      final formatter = AppInputFormatters.numbersOnly(
        messages: messages,
        onError: (message) => error = message,
      ).single;

      formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: 'x'),
      );

      expect(error, 'custom numbers');
    });
  });

  group('AppInputFormatters.email', () {
    TextEditingValue apply(String old, String next) {
      var value = TextEditingValue(text: old);
      for (final formatter in AppInputFormatters.email()) {
        value = formatter.formatEditUpdate(
          value,
          TextEditingValue(text: next),
        );
      }
      return value;
    }

    test('keeps the dot when the keyboard auto-inserts a space', () {
      expect(apply('qa', 'qa. ').text, 'qa.');
    });

    test('keeps a pasted address that carries stray whitespace', () {
      expect(apply('', ' qa.user@example.com\n').text,
          'qa.user@example.com');
    });

    test('allows plus addressing', () {
      expect(apply('', 'qa+1@example.com').text, 'qa+1@example.com');
    });

    test('still strips Arabic letters', () {
      expect(apply('', 'qaسم@example.com').text, 'qa@example.com');
    });

    test('reports filtered characters when a callback is given', () {
      String? error;
      final formatter =
          AppInputFormatters.email(onError: (message) => error = message).first;

      formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: 'qa '),
      );

      expect(error, InputFormatterMessages.english.invalidEmailFormat);
    });
  });

  group('AppInputFormatters.numbersOnly', () {
    test('keeps the digits of a code pasted with stray whitespace', () {
      final formatter = AppInputFormatters.numbersOnly().single;
      expect(
        formatter
            .formatEditUpdate(
              TextEditingValue.empty,
              const TextEditingValue(text: '123 456\n'),
            )
            .text,
        '123456',
      );
    });
  });
}

String _customMaxLength(int maxLength) => 'max $maxLength';
