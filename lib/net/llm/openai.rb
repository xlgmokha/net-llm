# frozen_string_literal: true

module Net
  module Llm
    class OpenAI
      DEFAULT_TIMEOUT = 60 * 2

      attr_reader :base_url, :model, :client

      def initialize(api_key:, base_url: "https://api.openai.com/v1", model: "gpt-4o-mini", timeout: DEFAULT_TIMEOUT)
        @base_url = base_url
        @client = Net::Hippie::Client.new(
          headers: Net::Hippie::Client::DEFAULT_HEADERS.merge({ "Authorization" => Net::Hippie.bearer_auth(api_key) }),
          open_timeout: timeout,
          read_timeout: timeout,
        )
        @model = model
      end

      def chat(messages, tools)
        response = client.post(
          "#{base_url}/chat/completions",
          body: { model: model, messages: messages, tools: tools, tool_choice: "auto" }
        )
        handle_response(response)
      end

      def models
        response = client.get(
          "#{base_url}/models",
        )
        handle_response(response)
      end

      def embeddings(input, model: "text-embedding-ada-002")
        response = client.post(
          "#{base_url}/embeddings",
          body: { model: model, input: input }
        )
        handle_response(response)
      end

      private

      def handle_response(response)
        raise "HTTP #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end
    end
  end
end
