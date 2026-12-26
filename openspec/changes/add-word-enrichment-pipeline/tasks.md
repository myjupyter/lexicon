# Tasks

Each numbered group is one chunk of at most 2 hours and ends with `flutter analyze` and `flutter test` passing and a short commit. Groups 1 to 3 add new code beside the current flow; group 4 switches over.

## 1. Pipeline engine

- [x] 1.1 Define run, step and step-result models and an in-memory store fake in `testing/`; verify with model tests
- [x] 1.2 Implement the worker (order, one at a time, appended steps, wake while busy); verify with engine tests using fake handlers
- [x] 1.3 Implement retry policies (attempt limit; none, fixed, linear, exponential delays; cap) with stored attempts; verify delays and limits in tests with fake time
- [x] 1.4 Implement word and queue failures, reset of `running` and discard of deleted words; verify each case in engine tests with fake time
- [x] 1.5 Commit `feat: add pipeline engine`

## 2. Grouped prompts and parsing

- [x] 2.1 Add the word-group model; verify with JSON round-trip tests
- [x] 2.2 Add `classify` and `group` prompts, schemas and parsers, including trimming extra senses and unique groups; verify with prompt and parser tests
- [x] 2.3 Raise `maxOutputTokens` to 4096; verify in the Gemini adapter test
- [x] 2.4 Commit `feat: add grouped word prompts`

## 3. Storage

- [x] 3.1 Add the version 2 tables and destructive upgrade and regenerate drift code; verify with a database test that upgrades from version 1
- [x] 3.2 Implement word and pipeline repositories with watch streams and one-transaction step completion; verify with repository tests
- [x] 3.3 Commit `feat: store words and pipeline state`

## 4. Enrichment flow

- [x] 4.1 Implement the `classify` and `group` handlers (their retry policies, duplicates, needs input, missing key); verify with handler tests
- [x] 4.2 Replace `AnalyzeWord` with save-and-queue, wire the worker in `config/`, and close the add sheet on submit; verify with use-case, bloc and widget tests
- [x] 4.3 Remove the old flat model, prompt and parser; verify analyzer and tests pass
- [x] 4.4 Commit `feat: fill words in the background`

## 5. Word list and details

- [x] 5.1 Make list and details follow the database streams and show state marks and groups; verify with bloc and widget tests
- [x] 5.2 Add Retry, accept suggestion and delete for unfinished words; verify with bloc and widget tests
- [x] 5.3 Commit `feat: show word groups and progress`

## 6. Resumption and notices

- [x] 6.1 Wake the worker on start, foreground, restored network and saved key (add `connectivity_plus`); verify with tests using a fake connectivity source
- [x] 6.2 Show the pause banner and duplicate notice; verify with widget tests
- [x] 6.3 Commit `feat: resume unfinished words`

## 7. Integration check

- [ ] 7.1 On a device with a real key: add "run", "record", "lead", "set", "ran" (duplicate) and "recieve"; add a word offline, restore the network; close the app mid-fill and reopen; remove the key and add a word. Verify behaviour matches the specs and no response is truncated
