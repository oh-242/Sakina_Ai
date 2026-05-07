class ErrorResponse {
  final int status;
  final String error;
  final String message;
  final String path;
  final String timestamp;
  final Map<String, String>? fieldErrors;

  ErrorResponse({
    required this.status,
    required this.error,
    required this.message,
    required this.path,
    required this.timestamp,
    this.fieldErrors,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) => ErrorResponse(
    status: json['status'],
    error: json['error'],
    message: json['message'],
    path: json['path'],
    timestamp: json['timestamp'],
    fieldErrors: json['fieldErrors'] != null
        ? Map<String, String>.from(json['fieldErrors'])
        : null,
  );
}
