# frozen_string_literal: true

require_relative "llm/version"
require_relative "llm/ollama"
require_relative "llm/anthropic"
require "net/hippie"
require "json"

module Net
  module Llm
    class Error < StandardError; end
    DEFAULT_TIMEOUT = 60 * 2

    class OpenAI
      attr_reader :api_key, :base_url, :model

      def initialize(api_key:, base_url: "https://api.openai.com/v1", model: "gpt-4o-mini")
        @api_key = api_key
        @base_url = base_url
        @model = model
      end

      def chat(messages, tools, timeout: DEFAULT_TIMEOUT)
        response = client(timeout).post(
          "#{base_url}/chat/completions",
          headers: auth_headers,
          body: { model: model, messages: messages, tools: tools, tool_choice: "auto" }
        )
        handle_response(response)
      end

      def models(timeout: DEFAULT_TIMEOUT)
        response = client(timeout).get(
          "#{base_url}/models",
          headers: auth_headers
        )
        handle_response(response)
      end

      def embeddings(input, model: "text-embedding-ada-002", timeout: DEFAULT_TIMEOUT)
        response = client(timeout).post(
          "#{base_url}/embeddings",
          headers: auth_headers,
          body: { model: model, input: input }
        )
        handle_response(response)
      end

      private

      def client(timeout)
        Net::Hippie::Client.new(
          read_timeout: timeout,
          open_timeout: timeout
        )
      end

      def auth_headers
        { "Authorization" => Net::Hippie.bearer_auth(api_key) }
      end

      def handle_response(response)
        raise "HTTP #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end
    end
  end
end
