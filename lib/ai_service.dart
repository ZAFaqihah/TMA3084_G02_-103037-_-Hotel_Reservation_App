/// What the AI screen needs. The screen uses this class only, so tests can
/// use [FakeAiService] and never call Gemini.
abstract class AiService {
  Future<String> ask(String prompt);
}

class AiException implements Exception {
  const AiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Too many requests (quota). The user should wait and try again.
class RateLimitException extends AiException {
  const RateLimitException()
      : super('Too many requests. Please wait a minute and try again.');
}

/// For tests. Returns [answer], or throws [error], after [delay].
class FakeAiService implements AiService {
  FakeAiService({this.answer = 'Fake answer', this.error, this.delay = Duration.zero});

  final String answer;
  final Object? error;
  final Duration delay;
  final List<String> prompts = [];

  @override
  Future<String> ask(String prompt) async {
    prompts.add(prompt);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error != null) throw error!;
    return answer;
  }
}
