import 'package:drift/drift.dart';

import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/data/services/local_storage/app_database.dart';

Future<void> deleteOrphanContexts(AppDatabase database) =>
    database.transaction(() async {
      final contexts = database.contexts;
      final linkedIds = database.selectOnly(database.wordContexts)
        ..addColumns([database.wordContexts.contextId]);
      final orphans = await (database.select(
        contexts,
      )..where((row) => row.id.isNotInQuery(linkedIds))).get();
      final ids = [for (final orphan in orphans) orphan.id];
      if (ids.isEmpty) return;
      await (database.delete(database.pipelineRuns)..where(
            (runs) =>
                runs.subjectType.equals(contextSubjectType) &
                runs.subjectId.isIn(ids),
          ))
          .go();
      await (database.delete(contexts)..where((row) => row.id.isIn(ids))).go();
    });
