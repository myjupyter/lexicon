<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/lexicon-logo-dark.svg">
    <img src="docs/lexicon-logo-light.svg" alt="Lexicon" width="360">
  </picture>
</p>

> [!WARNING]
> Lexicon is under development. Features and data formats may change.

Lexicon is a Flutter app for capturing words in a language you are learning. An AI provider of your choice explains each word, and your words are stored on your device.

## AI providers

Choose the provider on the **AI model** screen in settings. Each one keeps its own API key and model.

| Provider | API key |
| --- | --- |
| Google Gemini (default) | required |
| OpenAI | required |
| Anthropic | required |
| Mistral | required |
| DeepSeek | required |
| GLM | required |
| Custom OpenAI-compatible server, such as Ollama | optional |

A custom server needs its address, for example `http://192.168.1.20:11434/v1`. Plain `http` is accepted only for a server on your device or local network.
