# Tasks

## 1. Model in requests

- [x] 1.1 Store the chosen model in `SettingsRepository` with the default `gemini-3.5-flash-lite`; verify with repository tests
- [x] 1.2 Pass the model id through `LanguageModel.generateJson`, `ModelRequests`, and `WordQueue`, and update `model_id` when a step succeeds; verify that a model change between steps is used and recorded
- [x] 1.3 Commit `feat: use the chosen model`

## 2. Provider calls and errors

- [x] 2.1 Map 402 to `InvalidKey` and 404 to `ModelUnavailable`, add `StepError.modelUnavailable` and the new texts; verify with service, pipeline, and widget tests
- [x] 2.2 List text models across all pages; verify filtering and paging with service tests
- [x] 2.3 Add the ping check; verify success, truncated reply, and each failure with service tests
- [x] 2.4 Commit `feat: list models and check the key`

## 3. AI model screen

- [x] 3.1 Add `AiModelBloc` and move key state out of `SettingsBloc`; verify with bloc tests for key, model list, selection, and check
- [x] 3.2 Build the Material 3 screen and the settings entry, moving the key tile, guide link, and notice; verify with widget tests
- [x] 3.3 Open the screen from "Open settings" actions on key and model problems; verify with widget tests
- [x] 3.4 Resume the queue on model choice and successful check; verify with resume trigger tests
- [x] 3.5 Commit `feat: add AI model screen`

## 4. Integration check

- [x] 4.1 On a device with a real key: compare the model list with AI Studio, switch models and add a word, run the check with a valid key, a revoked key, and offline. Verify behaviour matches the specs
