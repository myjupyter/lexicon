import 'package:flutter/foundation.dart' show immutable;

typedef CategoryAssignments = Map<String, Set<String>>;

extension CategoryWordCounts on CategoryAssignments {
  int wordCount(String categoryId) =>
      values.where((ids) => ids.contains(categoryId)).length;
}

@immutable
class Category {
  const Category({required this.id, required this.name, this.icon});

  static const maxNameLength = 30;

  final String id;
  final String name;
  final String? icon;

  String get label => icon == null ? name : '$icon $name';

  bool matches(String query) =>
      name.toLowerCase().contains(query.trim().toLowerCase());

  @override
  bool operator ==(Object other) =>
      other is Category &&
      other.id == id &&
      other.name == name &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(id, name, icon);
}
