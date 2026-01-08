# Net::Llm

A minimal Ruby gem providing interfaces to connect to OpenAI, Ollama, Anthropic (Claude), and VertexAI LLM APIs.

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add net-llm
```

If bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install net-llm
```

## Usage

### OpenAI

```ruby
require 'net/llm'

client = Net::Llm::OpenAI.new(
  api_key: ENV['OPENAI_API_KEY'],
  model: 'gpt-4o-mini'
)

messages = [
  { role: 'user', content: 'Hello!' }
]

response = client.chat(messages, [])
puts response.dig('choices', 0, 'message', 'content')
```

#### Custom Base URL

```ruby
client = Net::Llm::OpenAI.new(
  api_key: ENV['OPENAI_API_KEY'],
  base_url: 'https://custom-openai-compatible-api.com/v1',
  model: 'gpt-4o-mini'
)
```

#### With Tools

```ruby
tools = [
  {
    type: 'function',
    function: {
      name: 'get_weather',
      description: 'Get current weather',
      parameters: {
        type: 'object',
        properties: {
          location: { type: 'string' }
        },
        required: ['location']
      }
    }
  }
]

response = client.chat(messages, tools)
```

### Ollama

```ruby
require 'net/llm'

client = Net::Llm::Ollama.new(
  host: 'localhost:11434',
  model: 'gpt-oss:latest'
)

messages = [
  { role: 'user', content: 'Hello!' }
]

response = client.chat(messages)
puts response['message']['content']
```

#### With Tools

```ruby
tools = [
  {
    type: 'function',
    function: {
      name: 'get_weather',
      description: 'Get current weather',
      parameters: {
        type: 'object',
        properties: {
          location: { type: 'string' }
        },
        required: ['location']
      }
    }
  }
]

response = client.chat(messages, tools)
```

#### Streaming

```ruby
client.chat(messages) do |chunk|
  print chunk.dig('message', 'content')
end
```

#### Generate

```ruby
response = client.generate('Write a haiku')
puts response['response']

client.generate('Write a haiku') do |chunk|
  print chunk['response']
end
```

#### Other Endpoints

```ruby
client.embeddings('Hello world')
client.tags
client.show('llama2')
```

### Anthropic (Claude)

```ruby
require 'net/llm'

client = Net::Llm::Anthropic.new(
  api_key: ENV['ANTHROPIC_API_KEY'],
  model: 'claude-sonnet-4-20250514'
)

messages = [
  { role: 'user', content: 'Hello!' }
]

response = client.messages(messages)
puts response.dig('content', 0, 'text')
```

#### With System Prompt

```ruby
response = client.messages(
  messages,
  system: 'You are a helpful assistant'
)
```

#### Streaming

```ruby
client.messages(messages) do |event|
  if event['type'] == 'content_block_delta'
    print event.dig('delta', 'text')
  end
end
```

#### With Tools

```ruby
tools = [
  {
    name: 'get_weather',
    description: 'Get current weather',
    input_schema: {
      type: 'object',
      properties: {
        location: { type: 'string' }
      },
      required: ['location']
    }
  }
]

response = client.messages(messages, tools: tools)
```

### VertexAI

```ruby
require 'net/llm'

client = Net::Llm::VertexAI.new(
  project_id: ENV['GOOGLE_CLOUD_PROJECT'],
  region: ENV.fetch('GOOGLE_CLOUD_REGION', 'us-east5'),
  model: 'claude-opus-4-5@20251101'
)

messages = [
  { role: 'user', content: 'Hello!' }
]

response = client.messages(messages)
puts response.dig('content', 0, 'text')
```

Uses Application Default Credentials (ADC) for authentication. Run `gcloud auth application-default login` to configure.

### Unified Fetch Interface

All providers support a unified `fetch` method with a normalized response format:

```ruby
result = client.fetch(messages, tools)

result[:type]        # :complete
result[:content]     # "Response text"
result[:thinking]    # Extended thinking (Claude only)
result[:tool_calls]  # [{ id:, name:, arguments: }]
result[:stop_reason] # :end_turn, :tool_use, :max_tokens
```

#### Streaming

```ruby
client.fetch(messages, tools) do |chunk|
  case chunk[:type]
  when :delta
    print chunk[:content]
  when :complete
    puts "\nDone: #{chunk[:stop_reason]}"
  end
end
```

## Error Handling

All non-streaming API methods return error information as a hash when requests fail:

```ruby
response = client.chat(messages, tools)

if response["code"]
  puts "Error #{response["code"]}: #{response["body"]}"
else
  puts response.dig('choices', 0, 'message', 'content')
end
```

Streaming methods still raise exceptions on HTTP errors.

## API Coverage

### OpenAI
- `/v1/chat/completions` (with tools support)
- `/v1/models`
- `/v1/embeddings`

### Ollama
- `/api/chat` (with streaming and tools)
- `/api/generate` (with streaming)
- `/api/embed`
- `/api/tags`
- `/api/show`

### Anthropic (Claude)
- `/v1/messages` (with streaming and tools)

### VertexAI
- Claude models via Google Cloud AI Platform (with streaming and tools)

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Send me an email. For instructions see https://git-send-email.io/.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
