// ignore_for_file: constant_identifier_names

class Prefkeys {
  Prefkeys._();

  /// Hive Storage Keys
  /// All the keys used to store data in Hive local storage

  // Notification related keys
  static const String NOTIFICATION_ENABLED = 'notification_enabled';
  static const String NOTIFICATION_PERMISSION_ASKED = 'notification_permission_asked';
  static const String ONESIGNAL_ID = 'onesignal_id';

  // Add other app-specific keys here as needed
  static const String USER_ID = 'user_id';
  static const String USER_TOKEN = 'user_token';
  static const String IS_LOGGED_IN = 'is_logged_in';
  static const String USER_NAME = 'user_name';
  static const String USER_EMAIL = 'user_email';
  static const String LANGUAGE_CODE = 'language_code';
  static const String THEME_MODE = 'theme_mode';
}
