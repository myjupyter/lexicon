import '../../../data/repositories/context_repository.dart';
import '../../models/source_context.dart';

class TextLinks {
  const TextLinks({required this._contexts});

  final ContextRepository _contexts;

  Future<void> attach(String wordId, String contextId, List<WordSpan> spans) =>
      _contexts.link(wordId: wordId, contextId: contextId, spans: spans);

  Future<void> move({required String from, required String to}) =>
      _contexts.moveLinks(from: from, to: to);
}
