import 'package:equatable/equatable.dart';

/// Erorile asa cum le vede stratul Domain si UI-ul.
/// Stratul Data transforma exceptiile tehnice (HTTP, JSON) in Failure.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Fara internet sau serverul nu a raspuns la timp.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Serverul a raspuns cu un cod de eroare (4xx / 5xx).
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Raspunsul nu a putut fi deserializat.
final class ParsingFailure extends Failure {
  const ParsingFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
