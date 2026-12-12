/// The kinds of errors the UI knows how to explain.
enum ApiErrorType {
  noInternet,
  timeout,
  serverDown,
  invalidKey,
  quotaReached,
  badRequest,
  emptyResult,
  unsupportedCurrency,
  unknown,
}

/// Every service throws this instead of raw http / format errors, so the UI
/// only has one type of error to handle.
class ApiException implements Exception {
  final ApiErrorType type;
  final String message;

  const ApiException(this.type, this.message);

  /// Should the UI offer a Retry button?
  /// Not for an unsupported currency: retrying would give the same answer.
  bool get canRetry => type != ApiErrorType.unsupportedCurrency;

  /// Turns an HTTP status code into a clear message.
  factory ApiException.fromStatus(int status, String apiName) {
    if (status == 401 || status == 403) {
      return ApiException(ApiErrorType.invalidKey,
          '$apiName refused the request: the API key is invalid or not allowed ($status).');
    }
    if (status == 429) {
      return ApiException(ApiErrorType.quotaReached,
          '$apiName quota reached. Try again later.');
    }
    if (status == 400 || status == 404 || status == 422) {
      return ApiException(ApiErrorType.badRequest,
          '$apiName could not answer this request ($status).');
    }
    if (status >= 500) {
      return ApiException(ApiErrorType.serverDown,
          '$apiName is currently unavailable ($status).');
    }
    return ApiException(
        ApiErrorType.unknown, 'Unexpected answer from $apiName ($status).');
  }

  @override
  String toString() => 'ApiException($type): $message';
}
