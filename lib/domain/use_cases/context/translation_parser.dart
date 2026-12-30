import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';

String parseTranslation(String responseText) =>
    asText(decodeResponse(responseText)['translation'], 'translation');
