# Net::Llm

A minimal Ruby gem providing interfaces to connect to OpenAI, Ollama, and Anthropic (Claude) LLM APIs.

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

## API Coverage

### OpenAI
- `/v1/chat/completions` (with tools support)

### Ollama
Coming soon

### Anthropic (Claude)
Coming soon

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/xlgmokha/net-llm.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
