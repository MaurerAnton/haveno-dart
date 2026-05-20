class HavenoError extends Error {
  final String message;
  final int? code;

  HavenoError(this.message, [this.code]);

  @override
  String toString() {
    if (code != null) {
      return 'HavenoError(code: $code): $message';
    }
    return 'HavenoError: $message';
  }
}
