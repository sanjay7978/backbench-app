/// Small result type: either [Ok] with a value or [Err] with a message.
/// `sealed` lets Dart check that a `switch` covers both cases.
sealed class Result<T> {
  const Result();
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.message, [this.error, this.stackTrace]);
  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}
