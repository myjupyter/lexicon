# Tasks

## 1. Subject and storage

- [x] 1.1 Limit dropping `words` to `from < 2` and add the version 3 migration of `pipeline_runs`; verify with a test that a version 2 database keeps its words, runs and steps
- [x] 1.2 Add `Subject`, replace `wordId` in the run model, store and repositories (lookup by subject and type, replace on insert); verify repository tests, including two pipeline types on one subject
- [x] 1.3 Delete runs together with the word and join only `enrich` runs in word queries; verify tests for deletion, duplicate removal and deletion during a request
- [x] 1.4 Run `flutter analyze` and `flutter test`, then commit

## 2. Pipeline definitions

- [x] 2.1 Add `PipelineDefinition` and make the worker resolve handlers by run type and step kind; verify with a worker test running a pipeline over a non-word subject
- [x] 2.2 Describe `enrich` as a definition used by `WordQueue` and `dependencies.dart`; verify existing enrichment and queue tests pass
- [x] 2.3 Run `flutter analyze` and `flutter test`, then commit
