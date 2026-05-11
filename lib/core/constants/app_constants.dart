class AppConstants {
  static const String appName = 'DevConnect';
  static const String githubClientId = 'YOUR_GITHUB_CLIENT_ID';
  static const String githubClientSecret = 'YOUR_GITHUB_CLIENT_SECRET';
  static const String githubRedirectUrl = 'devconnect://login-callback';
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}
