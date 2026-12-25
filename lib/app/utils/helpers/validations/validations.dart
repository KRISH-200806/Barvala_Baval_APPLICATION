import 'package:sabhaya_parivar/app/utils/constants/app_strings.dart';
import 'package:flutter/services.dart';

/// List of 50+ Sabhaya surname variations to remove (case-insensitive)

/// These variations cover common misspellings and similar sounding surnames

const List<String> _sabhayaSurnameVariations = [
  // Primary variations
  'Sabhaya',

  'Sabahaya',

  'Sabhayaa',

  'Sabhaiya',

  'Sabhiya',

  'Sabhya',

  'Sabaya',

  'Sabhy',

  'Sabhaia',

  'Sabhaeya',

  'Sabheya',

  'Sabhyaa',

  'Sabhaiyaa',

  'Sabhaiaa',

  'Sabheyaa',

  'Sabhyaya',

  'Sabhiyaa',

  'Sabheia',

  'Sabha',

  'Sabhi',

  'Sabhyia',

  'Sabhyyaa',

  'Sabaiya',

  'Sabeya',

  'Sabhiyaan',

  'Sabhey',

  'Sabhaey',

  'Sabaiyaa',

  'Sabhiyaaa',

  'Sabaiyya',

  'Sabhaa',

  'Sabhiyae',

  'Sabhiyaey',

  'Sabhyeya',

  'Sabheaiya',

  'Sabhyaiya',

  'Sabhiyaay',

  'Sabhay',

  'Sabhaiy',

  'Sabhaye',

  'Sabhiyay',

  'Sabhayay',

  'Sabhayee',

  'Sabhiai',

  'Sabhiay',

  'Sabhaiyya',

  'Sabhiyya',

  'Sabhyya',

  'Sabhaeiyaa',

  'Sabhaeiy',

  'Sabhaeyy',

  'Chhabhaya',

  'Chabhaya',

  'Chhabhayaan',

  'Sabhaay',

  'Sabhaayaa',

  'Sabhaayee',

  'Sabhata',

  'Sabhayu',
];

/// List of Gujarati Sabhaya surname variations (સભાયા and similar)

/// These cover common variations in Gujarati script

const List<String> _sabhayaSurnameVariationsGujarati = [
  // Primary Gujarati variations
  'સભાયા',

  'સભાયાઆ',

  'સભૈયા',

  'સભીયા',

  'સભ્યા',

  'સબાયા',

  'સભાઈયા',

  'સભેયા',

  'સભ્યાઆ',

  'સભૈયાઆ',

  'સભાઈઆ',

  'સભેયાઆ',

  'સભ્યયા',

  'સભીયાઆ',

  'સભેઈઆ',

  'સભા',

  'સભી',

  'સભ્યીઆ',

  'સભ્ય્યાઆ',

  'સબૈયા',

  'સબેયા',

  'સભીયાન',

  'સભેય',

  'સભાએય',

  'સબૈયાઆ',

  'સભીયાઆઆ',

  'સબૈય્યા',

  'સભાઆ',

  'સભીયાએ',

  'સભીયાએય',

  'સભ્યેયા',

  'સભેઐયા',

  'સભ્યૈયા',

  'સભીયાય',

  'સભાય',

  'સભૈય',

  'સભાયે',

  'સભીયાય',

  'સભાયાય',

  'સભાયી',

  'સભીઐ',

  'સભીઆય',

  'સભૈય્યા',

  'સભીય્યા',

  'સભ્ય્યા',

  'સભાએઈયાઆ',

  'સભાએઈય',

  'સભાએય્ય',

  'છભાયા',

  'ચભાયા',

  'છભાયાન',

  'સભાઆય',

  'સભાઆયાઆ',

  'સભાઆયી',

  'સભાતા',

  'સભાયુ',
];

/// Removes Sabhaya surname variations from a name string (if present at the end)

/// Returns the cleaned name with proper trimming

String removeSabhayaSurname(String input) {
  if (input.trim().isEmpty) return input;

  String result = input.trim();

  // Sort variations by length (longest first) to avoid partial matches

  final sortedVariations = List<String>.from(_sabhayaSurnameVariations)
    ..sort((a, b) => b.length.compareTo(a.length));

  for (final variation in sortedVariations) {
    // Create a regex pattern to match the surname at the end of the string

    // with optional space before it

    final pattern = RegExp(
      r'\s+' + RegExp.escape(variation) + r'$',
      caseSensitive: false,
    );

    if (pattern.hasMatch(result)) {
      result = result.replaceFirst(pattern, '').trim();

      break; // Only remove one occurrence (the surname at the end)
    }

    // Also check if the entire input is just the surname (rare case)

    if (result.toLowerCase() == variation.toLowerCase()) {
      return ''; // Return empty if only surname was entered
    }
  }

  return result;
}

/// Removes Gujarati Sabhaya surname variations from a string (if present at the end)

String removeSabhayaSurnameGujarati(String input) {
  if (input.trim().isEmpty) return input;

  String result = input.trim();

  // Sort variations by length (longest first)

  final sortedVariations = List<String>.from(_sabhayaSurnameVariationsGujarati)
    ..sort((a, b) => b.length.compareTo(a.length));

  for (final variation in sortedVariations) {
    // Gujarati doesn't have case sensitivity, so we just match exactly

    final pattern = RegExp(r'\s+' + RegExp.escape(variation) + r'$');

    if (pattern.hasMatch(result)) {
      result = result.replaceFirst(pattern, '').trim();

      break;
    }

    if (result == variation) {
      return '';
    }
  }

  return result;
}

/// A TextInputFormatter for Gujarati Name fields that:

/// 1. Removes Sabhaya surname variations ONLY when user types a space after the surname

///

/// This is used for "Name in Gujarati" and "Father Name in Gujarati" fields

class GujaratiSurnameNormalizationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final String text = newValue.text;

    // Check if user just typed a space

    final bool userJustTypedSpace =
        text.endsWith(' ') &&
        (oldValue.text.isEmpty || !oldValue.text.endsWith(' '));

    String formattedText = text;

    // Step 1: Normalize multiple consecutive spaces

    formattedText = formattedText.trimLeft().replaceAll(RegExp(r'\s{2,}'), ' ');

    // Step 2: Remove surname variations ONLY when user types a space after a surname

    if (userJustTypedSpace) {
      String textWithoutTrailingSpace = formattedText.trimRight();

      String cleanedText = removeSabhayaSurnameGujarati(
        textWithoutTrailingSpace,
      );

      if (cleanedText != textWithoutTrailingSpace) {
        formattedText = cleanedText.isEmpty ? '' : '$cleanedText ';
      }
    }

    // Preserve cursor position

    int cursorOffset = newValue.selection.baseOffset;

    if (cursorOffset > formattedText.length) {
      cursorOffset = formattedText.length;
    }

    return TextEditingValue(
      text: formattedText,

      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

/// A TextInputFormatter that:

/// 1. Converts each word to Title Case (first letter uppercase, rest lowercase)

/// 2. Removes Sabhaya surname variations ONLY when user types a space after the surname

///

/// This is used for Name and Father Name fields in the Parivar App

class SurnameNormalizationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final String text = newValue.text;

    // Check if user just typed a space (new character is a space)

    final bool userJustTypedSpace =
        text.endsWith(' ') &&
        (oldValue.text.isEmpty || !oldValue.text.endsWith(' '));

    // Step 1: Apply Title Case formatting

    final List<String> words = text.split(' ');

    final List<String> capitalizedWords = words.map((word) {
      if (word.isEmpty) return word;

      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();

    String formattedText = capitalizedWords.join(' ');

    // Step 2: Normalize multiple consecutive spaces to single space

    // Remove leading spaces and normalize middle spaces

    formattedText = formattedText.trimLeft().replaceAll(RegExp(r'\s{2,}'), ' ');

    // Step 3: Remove surname variations ONLY when user types a space after a surname

    // This means: user finished typing a word and pressed space

    if (userJustTypedSpace) {
      // Remove trailing space temporarily to check if the last word is a surname

      String textWithoutTrailingSpace = formattedText.trimRight();

      String cleanedText = removeSabhayaSurname(textWithoutTrailingSpace);

      // If surname was removed, use the cleaned text (with a trailing space for next word)

      if (cleanedText != textWithoutTrailingSpace) {
        formattedText = cleanedText.isEmpty ? '' : '$cleanedText ';
      }
    }

    // Preserve cursor position as best as possible

    int cursorOffset = newValue.selection.baseOffset;

    if (cursorOffset > formattedText.length) {
      cursorOffset = formattedText.length;
    }

    return TextEditingValue(
      text: formattedText,

      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

/// A TextInputFormatter that converts each word to Title Case

class TitleCaseTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final String text = newValue.text;

    final List<String> words = text.split(' ');

    final List<String> capitalizedWords = words.map((word) {
      if (word.isEmpty) return word;

      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).toList();

    final String newText = capitalizedWords.join(' ');

    return TextEditingValue(text: newText, selection: newValue.selection);
  }
}

/// A TextInputFormatter that converts all input to lowercase

class LowercaseTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
    );
  }
}

class AppValidations {
  AppValidations._();

  static String? verificationCodeValidation(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.T.emptyVerificationCode;
    } else if (value.length != 4) {
      return 'Please enter a valid 4-digit OTP';
    }

    return null;
  }

  static String? phoneNumberValidation(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (value.trim().length != 10) {
      return 'Please enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? passwordValidation(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.T.emptyPassword;
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters · પાસવર્ડ ઓછામાં ઓછો 6 અક્ષરનો હોવો જોઈએ';
    }
    return null;
  }

  static String? newPasswordValidation(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.T.lbl_please_enter_new_password;
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters · પાસવર્ડ ઓછામાં ઓછો 6 અક્ષરનો હોવો જોઈએ';
    }
    return null;
  }

  static String? confirmPasswordValidation(
    String? value,
    String otherPasswordValue,
  ) {
    if (value == null || value.isEmpty) {
      return AppStrings.T.emptyConfirmPassword;
    }

    if (otherPasswordValue.isEmpty) return null;

    if (otherPasswordValue != value) return AppStrings.T.passwordMismatch;

    return null;
  }

  static final RegExp _emailRegExp = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  /// Returns true if the email matches valid email RegExp
  static bool isValidEmail(String? value) {
    if (value == null) return false;
    final email = value.trim();
    if (email.isEmpty) return false;

    return _emailRegExp.hasMatch(email);
  }

  static String? emailValidation(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.T.emptyEmail;

    if (!isValidEmail(value)) return AppStrings.T.invalidEmail;

    return null;
  }

  static String? emailOrMobileValidation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.T.lbl_empty_email_or_mobile;
    }

    if (isValidEmail(value)) {
      return null;
    }

    final trimmed = value.trim();
    if (trimmed.length == 10 && int.tryParse(trimmed) != null) {
      return null;
    }

    return AppStrings.T.lbl_invalid_email_or_mobile;
  }

  /// Validates if the field is not empty

  static String? validateRequired(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? validateRequiredGu(
    String? value, {
    String fieldName = 'આ ક્ષેત્ર',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName આવશ્યક છે.';
    }

    return null;
  }
}
