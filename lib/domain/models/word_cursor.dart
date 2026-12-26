import 'package:flutter/foundation.dart' show immutable;

@immutable
class WordCursor {
  const WordCursor({required this.createdAt, required this.rowId});

  final int createdAt;
  final int rowId;

  @override
  bool operator ==(Object other) =>
      other is WordCursor &&
      other.createdAt == createdAt &&
      other.rowId == rowId;

  @override
  int get hashCode => Object.hash(createdAt, rowId);
}
