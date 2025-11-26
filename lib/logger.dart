import 'dart:developer' as developer;

/// Простой логгер для приложения
class AppLogger {
  static final AppLogger _instance = AppLogger._internal();

  factory AppLogger() {
    return _instance;
  }

  AppLogger._internal();

  /// Форматирует сообщение с временной меткой
  String _formatMessage(String level, String message) {
    final now = DateTime.now();
    final timestamp =
        '${now.year}-${_pad(now.month)}-${_pad(now.day)} '
        '${_pad(now.hour)}:${_pad(now.minute)}:${_pad(now.second)}.${now.millisecond}';
    return '[$timestamp] [$level] $message';
  }

  /// Добавляет ведущий ноль к числам меньше 10
  String _pad(int value) => value.toString().padLeft(2, '0');

  /// Логирование информационного сообщения
  void info(String message, {String? tag}) {
    final prefix = tag != null ? '[$tag]' : '';
    final formattedMessage = _formatMessage('INFO', '$prefix $message');
    developer.log(formattedMessage, level: 800);
    print(formattedMessage);
  }

  /// Логирование отладочного сообщения
  void debug(String message, {String? tag}) {
    final prefix = tag != null ? '[$tag]' : '';
    final formattedMessage = _formatMessage('DEBUG', '$prefix $message');
    developer.log(formattedMessage, level: 500);
    print(formattedMessage);
  }

  /// Логирование предупреждения
  void warning(String message, {String? tag}) {
    final prefix = tag != null ? '[$tag]' : '';
    final formattedMessage = _formatMessage('WARNING', '$prefix $message');
    developer.log(formattedMessage, level: 900);
    print(formattedMessage);
  }

  /// Логирование ошибки
  void error(
    String message, {
    String? tag,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    final prefix = tag != null ? '[$tag]' : '';
    final formattedMessage = _formatMessage('ERROR', '$prefix $message');

    developer.log(
      formattedMessage,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );

    print(formattedMessage);
    if (error != null) print('Error: $error');
    if (stackTrace != null) print('StackTrace: $stackTrace');
  }

  /// Логирование критической ошибки
  void critical(
    String message, {
    String? tag,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    final prefix = tag != null ? '[$tag]' : '';
    final formattedMessage = _formatMessage('CRITICAL', '$prefix $message');

    developer.log(
      formattedMessage,
      level: 1200,
      error: error,
      stackTrace: stackTrace,
    );

    print(formattedMessage);
    if (error != null) print('Error: $error');
    if (stackTrace != null) print('StackTrace: $stackTrace');
  }
}

/// Глобальный экземпляр логгера для удобного доступа
final logger = AppLogger();
