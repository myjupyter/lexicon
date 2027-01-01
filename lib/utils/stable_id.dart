import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'package:lexicon/utils/lookup_key.dart';

/// The id that every device gives to the same word or category.
/// Changing it changes the ids of all saved rows.
String stableId(String kind, String name, String languageCode) => const Uuid()
    .v5(Namespace.url.value, jsonEncode([kind, lookupKey(name), languageCode]));
