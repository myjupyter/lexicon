import 'package:flutter/foundation.dart';

@immutable
class RunScope {
  const RunScope.only(this.types) : isExclusion = false;

  const RunScope.except(this.types) : isExclusion = true;

  static const all = RunScope.except({});

  final Set<String> types;
  final bool isExclusion;

  bool includes(String type) => types.contains(type) != isExclusion;
}
