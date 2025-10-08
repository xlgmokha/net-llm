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
        handle_response(http.post(
          "#{base_url}/chat/completions",
          headers: headers,
          body: { model: model, messages: messages, tools: tools, tool_choice: "auto" }
        ))
      end

      def models
        handle_response(http.get("#{base_url}/models", headers: headers))
      end

      def embeddings(input, model: "text-embedding-ada-002")
        handle_response(http.post(
          "#{base_url}/embeddings",
          headers: headers,
          body: { model: model, input: input },
        ))
      end

      private

      def headers
        { "Authorization" => Net::Hippie.bearer_auth(api_key) }
      end

      def handle_response(response)
        if response.is_a?(Net::HTTPSuccess)
          JSON.parse(response.body)
        else
          { "code" => response.code, "body" => response.body }
        end
      end
    end
  end
end
