## [Unreleased]

## [0.6.1] - 2025-01-14

### Fixed
- Reduced default `max_tokens` from 65536 to 64000 for Claude models
  - Fixes HTTP 400 errors on Vertex AI which caps at 64000

## [0.6.0] - 2025-01-14

### Added
- `GOOGLE_OAUTH_ACCESS_TOKEN` environment variable support for VertexAI provider
  - Token is fetched fresh on each request (no memoization) for long-running processes
  - Falls back to `gcloud auth application-default print-access-token` when not set

### Changed
- Increased default `max_tokens` from 1024 to 65536 for Claude models
  - Matches Claude Opus 4.5 / Sonnet 4 max output capacity

## [0.5.0] - 2025-01-07

### Added
- VertexAI provider for Claude models via Google Cloud
  - Uses Application Default Credentials (ADC) for authentication
  - Supports streaming and non-streaming modes
  - Model routing with NotImplementedError for unsupported models
- Unified `fetch(messages, tools = [], &block)` method across all providers
  - Normalized response format with `:delta` and `:complete` types
  - Consistent `tool_calls` structure: `{ id:, name:, arguments: }`
  - Thinking content support in streaming responses
- Claude class for shared Anthropic protocol logic
  - Automatic system message extraction from messages array
  - Message normalization for tool results and tool_calls
- Environment variable support for provider configuration
  - `OLLAMA_HOST` for Ollama (default: localhost:11434)
  - `OPENAI_API_KEY` and `OPENAI_BASE_URL` for OpenAI
  - `ANTHROPIC_API_KEY` for Anthropic
  - `GOOGLE_CLOUD_PROJECT` and `GOOGLE_CLOUD_REGION` for VertexAI

### Changed
- Refactored Anthropic provider to delegate to Claude class
- Refactored VertexAI provider to delegate to Claude class
- Updated default Anthropic model to claude-sonnet-4-20250514
- Updated default VertexAI model to claude-opus-4-5@20251101

### Fixed
- Fixed streaming tool_calls accumulation in Ollama provider
- Fixed error responses to include response body for debugging
- Fixed VertexAI model name format (@ separator instead of -)

## [0.4.0] - 2025-10-15
### Added
- Added tool/function calling support to Ollama provider
- Ollama `chat` method now accepts optional `tools` parameter matching OpenAI signature
- Tools work in both streaming and non-streaming modes
- Added comprehensive test coverage for tool functionality

### Changed
- Updated README with Ollama tools example
- Updated API coverage documentation

## [0.3.1] - 2025-10-08
### Fixed
- Added missing net-hippie runtime dependency to gemspec

## [0.3.0] - 2025-10-08
### Changed
- Refactored all providers to use net-hippie HTTP client
- Reduced code duplication across providers
- Improved error handling consistency

### Added
- Added net-hippie dependency for cleaner HTTP interactions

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
