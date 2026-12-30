import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

PipelineRun toRun(RunRow row) => PipelineRun(
  id: row.id,
  subject: Subject(row.subjectType, row.subjectId),
  type: row.type,
  status: PipelineStatus.values.byName(row.status),
  error: toStepError(row.errorCode),
  suggestion: row.suggestion,
  lane: row.lane,
  priority: row.priority,
  createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
);

RunRow toRunRow(PipelineRun run) => RunRow(
  id: run.id,
  subjectType: run.subject.type,
  subjectId: run.subject.id,
  type: run.type,
  status: run.status.name,
  errorCode: run.error?.name,
  suggestion: run.suggestion,
  lane: run.lane,
  priority: run.priority,
  createdAt: run.createdAt.millisecondsSinceEpoch,
);

StepError? toStepError(String? code) =>
    code == null ? null : StepError.values.byName(code);
