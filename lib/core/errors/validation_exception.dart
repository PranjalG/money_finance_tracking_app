/// Thrown when data passed to a repository breaks a business rule, such as a
/// zero amount or a transfer to the same account.
class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;

  @override
  String toString() => 'ValidationException: $message';
}
