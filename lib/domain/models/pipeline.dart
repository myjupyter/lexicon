import 'package:flutter/foundation.dart';

enum PipelineStatus { pending, running, done, failed, needsInput }

enum StepError {
  invalidOutput,
  serverError,
  rateLimited,
  network,
  invalidKey,
  missingKey,
  modelUnavailable,
  regionUnsupported,
  blocked,
  misspelled,
  wrongLanguage,
  notAWord,
  ambiguous,
  awaitingAnswer,
  unexpected,
}

@immutable
class Subject {
  const Subject(this.type, this.id);

  final String type;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is Subject && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

@immutable
class PipelineRun {
  const PipelineRun({
    required this.id,
    required this.subject,
    required this.type,
    required this.createdAt,
    this.status = PipelineStatus.pending,
    this.error,
    this.suggestion,
    this.lane,
    this.priority = 0,
  });

  final String id;
  final Subject subject;
  final String type;
  final DateTime createdAt;
  final PipelineStatus status;
  final StepError? error;
  final String? suggestion;
  final String? lane;
  final int priority;

  PipelineRun withStatus(
    PipelineStatus status, {
    StepError? error,
    String? suggestion,
  }) => PipelineRun(
    id: id,
    subject: subject,
    type: type,
    createdAt: createdAt,
    status: status,
    error: error,
    suggestion: suggestion,
    lane: lane,
    priority: priority,
  );

  Object get _fields =>
      (id, subject, type, createdAt, status, error, suggestion, lane, priority);

  @override
  bool operator ==(Object other) =>
      other is PipelineRun && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

@immutable
class NewStep {
  const NewStep(this.kind, {this.argument});

  final String kind;
  final String? argument;

  @override
  bool operator ==(Object other) =>
      other is NewStep && other.kind == kind && other.argument == argument;

  @override
  int get hashCode => Object.hash(kind, argument);
}

@immutable
class PipelineStep {
  const PipelineStep({
    required this.runId,
    required this.position,
    required this.kind,
    this.argument,
    this.status = PipelineStatus.pending,
    this.error,
    this.attempts = 0,
    this.nextAttemptAt,
  });

  final String runId;
  final int position;
  final String kind;
  final String? argument;
  final PipelineStatus status;
  final StepError? error;
  final int attempts;
  final DateTime? nextAttemptAt;

  PipelineStep withArgument(String argument) => PipelineStep(
    runId: runId,
    position: position,
    kind: kind,
    argument: argument,
    attempts: attempts,
  );

  PipelineStep withOutcome(
    PipelineStatus status, {
    StepError? error,
    int? attempts,
    DateTime? nextAttemptAt,
  }) => PipelineStep(
    runId: runId,
    position: position,
    kind: kind,
    argument: argument,
    status: status,
    error: error,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt,
  );

  Object get _fields =>
      (runId, position, kind, argument, status, error, attempts, nextAttemptAt);

  @override
  bool operator ==(Object other) =>
      other is PipelineStep && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

typedef ContentWrite = Future<void> Function();

sealed class StepResult {
  const StepResult();
}

final class StepSucceeded extends StepResult {
  const StepSucceeded({this.write, this.newSteps = const []});

  final ContentWrite? write;
  final List<NewStep> newSteps;
}

final class WordFailure extends StepResult {
  const WordFailure(this.error);

  final StepError error;
}

final class QueueFailure extends StepResult {
  const QueueFailure(this.error);

  final StepError error;
}

final class StepNeedsInput extends StepResult {
  const StepNeedsInput(this.error, {this.suggestion});

  final StepError error;
  final String? suggestion;
}

final class StepDiscarded extends StepResult {
  const StepDiscarded({this.write});

  final ContentWrite? write;
}
