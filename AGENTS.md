# AGENTS.md

## Project

Lexicon is a Flutter app for capturing words in a language the user is learning. An AI provider chosen by the user (Google Gemini, OpenAI, Anthropic, Mistral, DeepSeek, GLM or a custom OpenAI-compatible server, with the user's own API key) explains each word, and data is stored locally and synced to the user's own Google Drive. There is no backend.

## Architecture

Before adding or changing code in `lib/`, read `docs/arch_guide.md` and follow it.

Before adding or changing UI, read `docs/design_guide.md` and follow it.

## AI providers

`lib/domain/models/ai_provider.dart` describes each provider. Adding one means adding a description and, only if its API differs, an adapter in `lib/data/services/ai/`. Use cases, blocs and widgets never branch on a provider id.

## OpenSpec

Use OpenSpec (`openspec` CLI, `openspec/` folder, OpenSpec skills) **only when the user explicitly asks for it**. Do not start proposals, specs, or apply workflows on your own initiative. Otherwise, work directly on the request.

## Workflow

Run these checks for every change, and fix any issues before you call the change done or commit it:

1. Lint: `flutter analyze`
2. Tests: `flutter test`

Do not leave new analyzer warnings or failing tests behind.
