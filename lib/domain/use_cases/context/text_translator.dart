import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/context/translation_parser.dart';
import 'package:lexicon/domain/use_cases/context/translation_prompt.dart';

sealed class TextTranslation {
  const TextTranslation();
}

final class TranslationNotNeeded extends TextTranslation {
  const TranslationNotNeeded();
}

final class Translated extends TextTranslation {
  const Translated(this.translation);

  final String translation;
}

final class TranslationFailed extends TextTranslation {
  const TranslationFailed(this.error);

  final StepError error;
}

class TextTranslator {
  const TextTranslator(this._requests);

  final ModelRequests _requests;

  Future<TextTranslation> translate(
    String text, {
    required Language studied,
    required Language native,
  }) async {
    if (studied == native) return const TranslationNotNeeded();
    var translation = '';
    final result = await request(
      text,
      studied: studied,
      native: native,
      onTranslation: (translated) {
        translation = translated;
        return const StepSucceeded();
      },
    );
    return switch (result) {
      StepSucceeded() => Translated(translation),
      WordFailure(:final error) ||
      QueueFailure(:final error) => TranslationFailed(error),
      StepNeedsInput(:final error) => TranslationFailed(error),
      StepDiscarded() => const TranslationFailed(StepError.unexpected),
    };
  }

  Future<StepResult> request(
    String text, {
    required Language studied,
    required Language native,
    required StepResult Function(String translation) onTranslation,
  }) {
    final prompt = TranslationPrompt(studied: studied, native: native);
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: text,
      responseSchema: prompt.responseSchema,
      onResponse: (response, _) => onTranslation(parseTranslation(response)),
    );
  }
}
