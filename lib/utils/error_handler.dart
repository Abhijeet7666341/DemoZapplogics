class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is Exception) {
      String message = error.toString();
      if (message.contains('SocketException') || message.contains('NetworkException')) {
        return 'Network connection error. Please check your internet connection.';
      } else if (message.contains('TimeoutException')) {
        return 'Request timeout. Please try again.';
      } else if (message.contains('FormatException')) {
        return 'Data format error. Please contact support.';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  static bool isRetryable(dynamic error) {
    if (error is Exception) {
      String message = error.toString();
      return message.contains('SocketException') ||
          message.contains('NetworkException') ||
          message.contains('TimeoutException');
    }
    return true;
  }
}
