class ApiException implements Exception {
  ApiException(this.message, {this.status = 0, this.safety});

  final String message;
  final int status;
  final Map<String, dynamic>? safety;

  bool get offline => status == 0;

  @override
  String toString() => message;
}
