import 'dart:convert';
import 'package:intl/intl.dart';

extension StringValidator on String {
  bool isValidEmail() {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  bool isValidUsername() {
    return RegExp(r'^[a-zA-Z0-9._%+-]{3,}$').hasMatch(this);
  }

  bool isName() {
    final trimmed = trim();
    return RegExp(r'^[a-zA-ZÀ-ỹ\s]{3,}$').hasMatch(trimmed);
  }

  bool isPhoneNumber() {
    return RegExp(r'^\d{10}$').hasMatch(this);
  }

  bool passwordHasAtLeast8Characters() {
    return length >= 8;
  }

  bool passwordHasAtLeast1Uppercase() {
    return RegExp(r'[A-Z]').hasMatch(this);
  }

  bool passwordHasAtLeast1Lowercase() {
    return RegExp(r'[a-z]').hasMatch(this);
  }

  bool passwordHasAtLeast1Number() {
    return RegExp(r'[0-9]').hasMatch(this);
  }

  bool passwordHasAtLeast1SpecialCharacter() {
    return RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(this);
  }

  bool isValidPassword() {
    return passwordHasAtLeast8Characters() &&
        passwordHasAtLeast1Uppercase() &&
        passwordHasAtLeast1Lowercase() &&
        passwordHasAtLeast1Number() &&
        passwordHasAtLeast1SpecialCharacter();
  }

  String? getErrorPasswordMessage() {
    if (isEmpty) {
      return 'Password cannot be empty';
    } else if (!passwordHasAtLeast8Characters()) {
      return 'Password must be at least 8 characters long';
    } else if (!passwordHasAtLeast1Uppercase()) {
      return 'Password must have at least 1 uppercase letter';
    } else if (!passwordHasAtLeast1Lowercase()) {
      return 'Password must have at least 1 lowercase letter';
    } else if (!passwordHasAtLeast1Number()) {
      return 'Password must have at least 1 number';
    } else if (!passwordHasAtLeast1SpecialCharacter()) {
      return 'Password must have at least 1 special character';
    }
    return null;
  }

  String? getErrorEmailMessage() {
    if (isEmpty) {
      return 'Email cannot be empty';
    } else if (!isValidEmail()) {
      return 'Invalid email';
    }
    return null;
  }

  String? getErrorUsernameMessage() {
    if (isEmpty) {
      return 'Username cannot be empty';
    } else if (!isValidUsername()) {
      return 'Invalid username';
    }
    return null;
  }

  String? getErrorPhoneNumberMessage() {
    if (isEmpty) {
      return 'Phone number cannot be empty';
    } else if (!isPhoneNumber()) {
      return 'Invalid phone number';
    }
    return null;
  }

  String? getErrorCodeSystemMessage() {
    if (isEmpty) {
      return 'Code system cannot be empty';
    }
    return null;
  }

  String? getErrorNameMessage() {
    if (isEmpty) {
      return 'Name cannot be empty';
    } else if (!isName()) {
      return 'Invalid name';
    }
    return null;
  }
}

extension TokenExtension on String {
  DateTime getExpiryDateFromToken() {
    final parts = split('.');
    if (parts.length != 3) {
      throw Exception('Invalid token');
    }
    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final resp = utf8.decode(base64Url.decode(normalized));
    final map = json.decode(resp);
    final exp = map['exp'] * 1000;
    return DateTime.fromMillisecondsSinceEpoch(exp);
  }

  bool isTokenExpired() {
    final expiryDate = getExpiryDateFromToken();
    return expiryDate.isBefore(DateTime.now());
  }
}

extension CapitalizeExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension StringFormatter on String {
  String toTitleCase() {
    return split('_')
        .map(
          (word) => word.isNotEmpty
              ? word[0].toUpperCase() + word.substring(1).toLowerCase()
              : '',
        )
        .join(' ');
  }

  String removeBrackets() {
    return replaceAll(
      RegExp(r'\[.*?\]'),
      '',
    ).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String removeParentheses() {
    return replaceAll(RegExp(r'[()]'), '').trim();
  }

  String toFormattedTitle() {
    if (contains('_')) {
      return toTitleCase();
    }
    return split(' ')
        .map(
          (word) => word.isNotEmpty
              ? word[0].toUpperCase() + word.substring(1).toLowerCase()
              : '',
        )
        .where((word) => word.isNotEmpty)
        .join(' ');
  }
}

enum TextCaseType { none, upper, lower, title, sentence }

extension TextCaseExtension on String {
  String getTextByCasing(TextCaseType caseType) {
    switch (caseType) {
      case TextCaseType.upper:
        return toUpperCase();
      case TextCaseType.lower:
        return toLowerCase();
      case TextCaseType.title:
        return split(' ')
            .map(
              (word) => word.isNotEmpty
                  ? word[0].toUpperCase() + word.substring(1).toLowerCase()
                  : '',
            )
            .join(' ');
      case TextCaseType.sentence:
        return isEmpty
            ? this
            : this[0].toUpperCase() + substring(1).toLowerCase();
      case TextCaseType.none:
        return this;
    }
  }
}

extension DateTimeFormatting on DateTime {
  String toCustomFormat() {
    final DateFormat dateFormat = DateFormat("dd 'Th'MM HH:mm");
    return dateFormat.format(toLocal());
  }
}

extension DurationFormatting on Duration {
  String videoDuration() {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitHours = twoDigits(inHours);
    String twoDigitMinutes = twoDigits(inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(inSeconds.remainder(60));
    if (twoDigitHours == '00') {
      return '$twoDigitMinutes:$twoDigitSeconds';
    } else {
      return '$twoDigitHours:$twoDigitMinutes:$twoDigitSeconds';
    }
  }
}

extension DateFormatExtension on String {
  String toDateFormat() {
    try {
      DateTime dateTime = DateTime.parse(this);
      return DateFormat('dd/MM/yy HH:mm:ss').format(dateTime);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String toPercentage() {
    try {
      double value = double.parse(this);
      return '${value.toStringAsFixed(1)}%';
    } catch (e) {
      return this;
    }
  }
}
