import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

extension SharedPreferencesX on SharedPreferences {
  String? get getToken {
    return getString('token');
  }

  set setToken(String? value) {
    if (value == null) {
      remove('token');
    } else {
      setString('token', value);
    }
  }

  bool get isLoggedIn => getBool('IsLogin') ?? false;

  set isLoggedIn(bool value) {
    setBool('IsLogin', value);
  }

  String? get getAppLocal {
    return getString('appLocal');
  }

  set setAppLocal(String? value) {
    if (value == null) {
      remove('appLocal');
    } else {
      setString('appLocal', value);
    }
  }

  bool get isAdmin => getBool('isAdmin') ?? false;

  set isAdmin(bool value) {
    setBool('isAdmin', value);
  }

  String get userId => get('userId')?.toString() ?? '';

  set userId(String value) {
    setString('userId', value);
  }

  String? get getThemeMode {
    return getString('themeMode');
  }

  set setThemeMode(String? value) {
    if (value == null) {
      remove('themeMode');
    } else {
      setString('themeMode', value);
    }
  }
}

class AppDateUtils {
  static const List<String> _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  /// Formats date string or DateTime strictly to "DD-MM-YYYY" (e.g. "29-09-2026")
  static String formatDdMmYyyy(dynamic input) {
    if (input == null) return '';
    if (input is DateTime) {
      final day = input.day.toString().padLeft(2, '0');
      final month = input.month.toString().padLeft(2, '0');
      final year = input.year.toString().padLeft(4, '0');
      return '$day-$month-$year';
    }
    final raw = input.toString().trim();
    if (raw.isEmpty) return raw;

    final dt = parse(raw);
    if (dt != null) {
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year.toString().padLeft(4, '0');
      return '$day-$month-$year';
    }
    return raw;
  }

  /// Formats date string (e.g. "1-8-2026", "15-09-2026", "2026-08-01") or DateTime to "1 Aug 2026"
  static String format(dynamic input) {
    if (input == null) return '';
    if (input is DateTime) {
      return '${input.day.toString().padLeft(2, '0')} ${_months[input.month - 1]} ${input.year}';
    }
    final raw = input.toString().trim();
    if (raw.isEmpty) return raw;

    try {
      DateTime? dt;

      // 1. Try ISO or standard DateTime.tryParse (handles "2026-08-01", "1998-04-25T00:00:00")
      dt = DateTime.tryParse(raw);

      // 2. Try day-month-year or year-month-day with separators -, /, or .
      if (dt == null) {
        final parts = raw.split(RegExp(r'[-/.\s]+'));
        if (parts.length == 3) {
          final p0 = int.tryParse(parts[0]);
          final p1 = int.tryParse(parts[1]);
          final p2 = int.tryParse(parts[2]);

          if (p0 != null && p1 != null && p2 != null) {
            // Check if year is first: YYYY-MM-DD
            if (p0 > 1000) {
              final year = p0;
              final month = p1;
              final day = p2;
              if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
                dt = DateTime(year, month, day);
              }
            } else if (p2 > 1000 || p2 > 0) {
              // Day-Month-Year (e.g. 1-8-2026 or 15-09-2026)
              final day = p0;
              final month = p1;
              final year = p2 < 100 ? (p2 < 50 ? 2000 + p2 : 1900 + p2) : p2;
              if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
                dt = DateTime(year, month, day);
              }
            }
          } else if (p0 != null && p2 != null) {
            // Month might be a month name: e.g. "1 Aug 2026" or "1-Aug-2026"
            final day = p0;
            final mStr = parts[1].toLowerCase();
            const monthNames = [
              'jan',
              'feb',
              'mar',
              'apr',
              'may',
              'jun',
              'jul',
              'aug',
              'sep',
              'oct',
              'nov',
              'dec',
            ];
            final monthIndex = monthNames.indexWhere((m) => mStr.startsWith(m));
            if (monthIndex != -1) {
              final month = monthIndex + 1;
              final year = p2 < 100 ? (p2 < 50 ? 2000 + p2 : 1900 + p2) : p2;
              if (day >= 1 && day <= 31) {
                dt = DateTime(year, month, day);
              }
            }
          }
        }
      }

      // 3. Fallback to DateFormat parse if needed
      if (dt == null) {
        const formats = [
          'd-M-yyyy',
          'dd-MM-yyyy',
          'd/M/yyyy',
          'dd/MM/yyyy',
          'd MMM yyyy',
          'dd MMM yyyy',
          'd MMMM yyyy',
          'dd MMMM yyyy',
          'yyyy-MM-dd',
          'yyyy/MM/dd',
          'yyyy-M-d',
          'yyyy/M/d',
          'M-d-yyyy',
          'MM-dd-yyyy',
          'M/d/yyyy',
          'MM/dd/yyyy',
        ];
        for (final fmt in formats) {
          try {
            dt = DateFormat(fmt).parseStrict(raw);
            break;
          } catch (_) {}
        }
      }

      if (dt != null) {
        return '${dt.day.toString().padLeft(2, '0')} ${_months[dt.month - 1]} ${dt.year}';
      }
    } catch (_) {}

    return raw;
  }

  /// Parses date string tolerant of multiple formats into a DateTime
  static DateTime? parse(dynamic input) {
    if (input == null) return null;
    if (input is DateTime) return input;
    final raw = input.toString().trim();
    if (raw.isEmpty) return null;

    final dt = DateTime.tryParse(raw);
    if (dt != null) return dt;

    final parts = raw.split(RegExp(r'[-/.\s]+'));
    if (parts.length == 3) {
      final p0 = int.tryParse(parts[0]);
      final p1 = int.tryParse(parts[1]);
      final p2 = int.tryParse(parts[2]);

      if (p0 != null && p1 != null && p2 != null) {
        if (p0 > 1000) {
          if (p1 >= 1 && p1 <= 12 && p2 >= 1 && p2 <= 31) {
            return DateTime(p0, p1, p2);
          }
        } else if (p2 > 1000 || p2 > 0) {
          final year = p2 < 100 ? (p2 < 50 ? 2000 + p2 : 1900 + p2) : p2;
          if (p1 >= 1 && p1 <= 12 && p0 >= 1 && p0 <= 31) {
            return DateTime(year, p1, p0);
          }
        }
      } else if (p0 != null && p2 != null) {
        final mStr = parts[1].toLowerCase();
        const monthNames = [
          'jan',
          'feb',
          'mar',
          'apr',
          'may',
          'jun',
          'jul',
          'aug',
          'sep',
          'oct',
          'nov',
          'dec',
        ];
        final monthIndex = monthNames.indexWhere((m) => mStr.startsWith(m));
        if (monthIndex != -1) {
          final year = p2 < 100 ? (p2 < 50 ? 2000 + p2 : 1900 + p2) : p2;
          if (p0 >= 1 && p0 <= 31) {
            return DateTime(year, monthIndex + 1, p0);
          }
        }
      }
    }

    const formats = [
      'd-M-yyyy',
      'dd-MM-yyyy',
      'd/M/yyyy',
      'dd/MM/yyyy',
      'd MMM yyyy',
      'dd MMM yyyy',
      'yyyy-MM-dd',
      'yyyy/MM/dd',
    ];
    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parseStrict(raw);
      } catch (_) {}
    }
    return null;
  }
}

extension DateTimeX on DateTime {
  /// Formats DateTime to "1 Aug 2026"
  String get toFormattedDate => AppDateUtils.format(this);
}

extension StringX on String {
  String get convertMd5 => md5.convert(utf8.encode(this)).toString();

  /// Formats date string (e.g. "1-8-2026", "15-09-2026", "2026-08-01") to "1 Aug 2026"
  String get toFormattedDate => AppDateUtils.format(this);

  /// Parses date string tolerant of multiple formats into a DateTime
  DateTime? get toParsedDate => AppDateUtils.parse(this);

  /// Formats member full name strictly to: [First Name] [Father Name (optional)] [Surname]
  /// Example: "Sabhaya Janak" -> "Janak Sabhaya"
  /// Example: "સભાયા જનક" -> "જનક સભાયા"
  /// Example: "Janak", fatherName: "Kantibhai", surName: "Sabhaya" -> "Janak Kantibhai Sabhaya"
  String getFormattedFullName([String? fatherName, String? surName]) {
    final rawName = trim();
    if (rawName.isEmpty) {
      final parts = <String>[];
      if (fatherName != null && fatherName.trim().isNotEmpty) {
        parts.add(fatherName.trim());
      }
      if (surName != null && surName.trim().isNotEmpty) {
        parts.add(surName.trim());
      }
      return parts.join(' ');
    }

    final words = rawName
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    // Check if a word is a Sabhaya surname (English or Gujarati) or matches surName
    bool isSurnameWord(String word) {
      final clean = word.trim().toLowerCase();
      if (surName != null && surName.trim().isNotEmpty) {
        if (clean == surName.trim().toLowerCase()) return true;
      }
      const sabhayaSurnames = [
        'sabhaya',
        'sabahaya',
        'sabhayaa',
        'sabhaiya',
        'sabhiya',
        'sabhya',
        'sabaya',
        'sabhy',
        'sabhaia',
        'sabhaeya',
        'sabheya',
        'sabhyaa',
        'sabhaiyaa',
        'sabhaiaa',
        'sabheyaa',
        'sabhyaya',
        'sabhiyaa',
        'sabheia',
        'sabha',
        'sabhi',
        'sabhyia',
        'sabhyyaa',
        'sabaiya',
        'sabeya',
        'sabhay',
        'sabhaye',
        'chhabhaya',
        'chabhaya',
        'સભાયા',
        'સભાયાઆ',
        'સભૈયા',
        'સભીયા',
        'સભ્યા',
        'સબાયા',
        'સભાઈયા',
      ];
      return sabhayaSurnames.contains(clean);
    }

    // Extract leading surname if present (e.g. "Sabhaya Janak" -> extract "Sabhaya")
    String? leadingSurname;
    if (words.isNotEmpty && isSurnameWord(words.first)) {
      leadingSurname = words.removeAt(0);
    }

    // Extract trailing surname if present (e.g. "Janak Sabhaya" -> extract "Sabhaya")
    String? trailingSurname;
    if (words.isNotEmpty && isSurnameWord(words.last)) {
      trailingSurname = words.removeLast();
    }

    final nameWords = <String>[...words];

    // If fatherName is provided and not already in nameWords, append it
    if (fatherName != null && fatherName.trim().isNotEmpty) {
      final fClean = fatherName.trim();
      final fWords = fClean
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList();
      for (final fw in fWords) {
        if (!isSurnameWord(fw) &&
            !nameWords.any((nw) => nw.toLowerCase() == fw.toLowerCase())) {
          nameWords.add(fw);
        }
      }
    }

    // Determine the surname to place at the END
    String finalSurname = '';
    if (surName != null && surName.trim().isNotEmpty) {
      finalSurname = surName.trim();
    } else if (trailingSurname != null && trailingSurname.isNotEmpty) {
      finalSurname = trailingSurname;
    } else if (leadingSurname != null && leadingSurname.isNotEmpty) {
      finalSurname = leadingSurname;
    }

    // Strip any remaining internal surname words to avoid duplicate surnames
    nameWords.removeWhere((w) => isSurnameWord(w));

    // Place surname at the END
    if (finalSurname.isNotEmpty) {
      nameWords.add(finalSurname);
    } else if (leadingSurname != null && leadingSurname.isNotEmpty) {
      nameWords.add(leadingSurname);
    }

    return nameWords.isNotEmpty ? nameWords.join(' ') : rawName;
  }
}

extension BuildContextX on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}
