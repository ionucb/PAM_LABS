import 'error/failures.dart';

/// Rezultatul unei operatii: fie `Ok` cu o valoare, fie `Err` cu un Failure.
/// Use case-urile si repository-ul returneaza `Result` in loc sa arunce
/// exceptii, deci UI-ul trebuie sa trateze explicit ambele cazuri.
sealed class Result<T> {
  const Result();

  /// Valoarea, sau null daca rezultatul este o eroare.
  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
