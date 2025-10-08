## [Unreleased]

## [0.2.0] - 2025-10-08

- Add Ollama provider with streaming support
  - `/api/chat` endpoint with streaming
  - `/api/generate` endpoint with streaming
  - `/api/embed` endpoint for embeddings
  - `/api/tags` endpoint to list models
  - `/api/show` endpoint for model info
- Add Anthropic (Claude) provider with streaming support
  - `/v1/messages` endpoint with streaming
  - Support for system prompts
  - Support for tools/function calling
- Extend OpenAI provider
  - Add `/v1/models` endpoint
  - Add `/v1/embeddings` endpoint

## [0.1.0] - 2025-10-07

- Initial release
- OpenAI provider with chat/completions endpoint
- Support for OpenAI-compatible APIs via custom base_url
