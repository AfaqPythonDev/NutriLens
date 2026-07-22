/// Base failure abstraction for error handling across NutriLens.
abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Network connection failed. Please check your internet.'])
      : super(message, code: 'NETWORK_ERROR');
}

class NonFoodImageFailure extends Failure {
  const NonFoodImageFailure([String message = "This image doesn't appear to contain edible food or drink."])
      : super(message, code: 'NOT_FOOD');
}

class ApiRateLimitFailure extends Failure {
  const ApiRateLimitFailure([String message = 'API rate limit reached. Please wait a moment and try again.'])
      : super(message, code: 'RATE_LIMIT');
}

class ServiceFailure extends Failure {
  const ServiceFailure(String message, {String? code}) : super(message, code: code ?? 'SERVICE_ERROR');
}

class AuthFailure extends Failure {
  const AuthFailure(String message, {String? code}) : super(message, code: code ?? 'AUTH_ERROR');
}
