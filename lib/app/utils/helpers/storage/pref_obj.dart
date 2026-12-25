import 'package:hive_flutter/hive_flutter.dart';

/// Hive Storage Manager
/// Provides a simple interface to interact with Hive local storage
class Prefobj {
  Prefobj._();

  static HivePreferences? preferences;

  /// Initialize Hive storage
  static Future<void> init() async {
    await Hive.initFlutter();
    preferences = HivePreferences._();
    await preferences!._init();
  }

  /// Clear all stored data
  static Future<void> clear() async {
    await preferences?._clear();
  }
}

/// Internal class to handle Hive operations
class HivePreferences {
  HivePreferences._();

  static const String _boxName = 'sabhaya_parivar_box';
  Box? _box;

  /// Initialize the Hive box
  Future<void> _init() async {
    try {
      _box = await Hive.openBox(_boxName);
    } catch (e) {
      // If box is already open, get it
      if (Hive.isBoxOpen(_boxName)) {
        _box = Hive.box(_boxName);
      } else {
        // Corrupted or unreadable box: reset it so the app can still launch.
        // Only local flags live here (session token is in SharedPreferences).
        await Hive.deleteBoxFromDisk(_boxName);
        _box = await Hive.openBox(_boxName);
      }
    }
  }

  /// Store a value in Hive
  Future<void> put(String key, dynamic value) async {
    await _box?.put(key, value);
  }

  /// Retrieve a value from Hive
  dynamic get(String key) {
    return _box?.get(key);
  }

  /// Retrieve a value with a default fallback
  T? getWithDefault<T>(String key, T defaultValue) {
    final value = _box?.get(key);
    return value != null ? value as T : defaultValue;
  }

  /// Check if a key exists
  bool containsKey(String key) {
    return _box?.containsKey(key) ?? false;
  }

  /// Delete a specific key
  Future<void> delete(String key) async {
    await _box?.delete(key);
  }

  /// Clear all data (internal)
  Future<void> _clear() async {
    await _box?.clear();
  }

  /// Clear all data (public)
  Future<void> clear() async {
    await _box?.clear();
  }

  /// Get all keys
  Iterable<dynamic> get keys => _box?.keys ?? [];

  /// Get all values
  Iterable<dynamic> get values => _box?.values ?? [];

  /// Close the box
  Future<void> close() async {
    await _box?.close();
  }

  /// Delete the box completely
  Future<void> deleteBox() async {
    await _box?.deleteFromDisk();
  }
}
