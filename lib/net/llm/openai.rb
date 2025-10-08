# frozen_string_literal: true

module Net
  module Llm
    class OpenAI
      attr_reader :api_key, :base_url, :model, :http

      def initialize(api_key:, base_url: "https://api.openai.com/v1", model: "gpt-4o-mini", http: Net::Llm.http)
        @api_key = api_key
        @base_url = base_url
        @model = model
        @http = http
      end

      def chat(messages, tools)
        response = http.post(
          "#{base_url}/chat/completions",
          headers: headers,
          body: { model: model, messages: messages, tools: tools, tool_choice: "auto" }
        )
        handle_response(response)
      end

      def models
        response = http.get(
          "#{base_url}/models",
          headers: headers
        )
        handle_response(response)
      end

      def embeddings(input, model: "text-embedding-ada-002")
        response = http.post(
          "#{base_url}/embeddings",
          headers: headers,
          body: { model: model, input: input }
        )
        handle_response(response)
      end

      private

      def headers
        { "Authorization" => Net::Hippie.bearer_auth(api_key) }
      end

      def handle_response(response)
        raise "HTTP #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end
    end
  end
end
