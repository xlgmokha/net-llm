# frozen_string_literal: true

module Net
  module Llm
    class Anthropic
      attr_reader :api_key, :model, :http

      def initialize(api_key:, model: "claude-3-5-sonnet-20241022", http: Net::Llm.http)
        @api_key = api_key
        @model = model
        @http = http
      end

      def messages(messages, system: nil, max_tokens: 1024, tools: nil, &block)
        url = "https://api.anthropic.com/v1/messages"
        payload = build_payload(messages, system, max_tokens, tools, block_given?)

        if block_given?
          stream_request(url, payload, &block)
        else
          post_request(url, payload)
        end
      end

      private

      def build_payload(messages, system, max_tokens, tools, stream)
        payload = {
          model: model,
          max_tokens: max_tokens,
          messages: messages,
          stream: stream
        }
        payload[:system] = system if system
        payload[:tools] = tools if tools
        payload
      end

      def headers
        {
          "x-api-key" => api_key,
          "anthropic-version" => "2023-06-01"
        }
      end

      def post_request(url, payload)
        handle_response(http.post(url, headers: headers, body: payload))
      end

      def handle_response(response)
        if response.is_a?(Net::HTTPSuccess)
          JSON.parse(response.body)
        else
          { "code" => response.code, "body" => response.body }
        end
      end

      def stream_request(url, payload, &block)
        http.post(url, headers: headers, body: payload) do |response|
          raise "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

          buffer = ""
          response.read_body do |chunk|
            buffer += chunk

            while (event = extract_sse_event(buffer))
              next if event[:data].nil? || event[:data].empty?
              next if event[:data] == "[DONE]"

              json = JSON.parse(event[:data])
              block.call(json)

              break if json["type"] == "message_stop"
            end
          end
        end
      end

      def extract_sse_event(buffer)
        event_end = buffer.index("\n\n")
        return nil unless event_end

        event_data = buffer[0...event_end]
        buffer.replace(buffer[(event_end + 2)..-1] || "")

        event = {}
        event_data.split("\n").each do |line|
          if line.start_with?("event: ")
            event[:event] = line[7..-1]
          elsif line.start_with?("data: ")
            event[:data] = line[6..-1]
          elsif line == "data:"
            event[:data] = ""
          end
        end

        event
      end
    end
  end
end
