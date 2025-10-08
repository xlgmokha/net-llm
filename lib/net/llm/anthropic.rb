# frozen_string_literal: true

module Net
  module Llm
    class Anthropic
      attr_reader :api_key, :model

      def initialize(api_key:, model: "claude-3-5-sonnet-20241022")
        @api_key = api_key
        @model = model
      end

      def messages(messages, system: nil, max_tokens: 1024, tools: nil, &block)
        uri = URI("https://api.anthropic.com/v1/messages")
        payload = build_payload(messages, system, max_tokens, tools, block_given?)

        if block_given?
          stream_request(uri, payload, &block)
        else
          post_request(uri, payload)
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

      def post_request(uri, payload)
        http = Net::HTTP.new(uri.hostname, uri.port)
        http.use_ssl = true

        request = Net::HTTP::Post.new(uri)
        request["x-api-key"] = api_key
        request["anthropic-version"] = "2023-06-01"
        request["Content-Type"] = "application/json"
        request.body = payload.to_json

        response = http.start { |h| h.request(request) }
        raise "HTTP #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end

      def stream_request(uri, payload, &block)
        http = Net::HTTP.new(uri.hostname, uri.port)
        http.use_ssl = true
        http.read_timeout = 3600

        request = Net::HTTP::Post.new(uri)
        request["x-api-key"] = api_key
        request["anthropic-version"] = "2023-06-01"
        request["Content-Type"] = "application/json"
        request.body = payload.to_json

        http.start do |h|
          h.request(request) do |response|
            unless response.is_a?(Net::HTTPSuccess)
              raise "HTTP #{response.code}: #{response.body}"
            end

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
