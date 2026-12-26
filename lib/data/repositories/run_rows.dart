import '../../domain/models/pipeline.dart';
import '../services/local_storage/app_database.dart';

PipelineRun toRun(RunRow row) => PipelineRun(
  id: row.id,
  wordId: row.wordId,
  type: row.type,
  status: PipelineStatus.values.byName(row.status),
  error: toStepError(row.errorCode),
  suggestion: row.suggestion,
  createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
);

RunRow toRunRow(PipelineRun run) => RunRow(
  id: run.id,
  wordId: run.wordId,
  type: run.type,
  status: run.status.name,
  errorCode: run.error?.name,
  suggestion: run.suggestion,
  createdAt: run.createdAt.millisecondsSinceEpoch,
);

StepError? toStepError(String? code) =>
    code == null ? null : StepError.values.byName(code);
