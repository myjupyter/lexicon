# Proposal

## Why

The pipeline engine is meant to carry every action in the app, but a run can only belong to a word. Categories, and later storage sync, need pipelines over other kinds of objects.

## What Changes

- A run targets a subject (type and id) instead of a word.
- Each pipeline is described in one definition: its type, subject type, first steps and step handlers.
- A subject has at most one run per pipeline type.
- Deleting a word removes its runs explicitly, replacing the foreign-key cascade.
- The database is migrated in place; saved words and unfinished runs are kept.

No change in what the user sees.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is a refactor; `skip_specs` is set.

## Impact

`lib/domain/models/pipeline*.dart`, `lib/domain/use_cases/` (pipeline, enrichment, word queue), `lib/data/model/pipeline_tables.dart`, pipeline and word repositories, database schema version 3, `lib/config/dependencies.dart`, tests and fakes.

## Out of Scope

- Categories
- Sync to Google Drive
- A second queue or per-queue pausing
- New pipelines
