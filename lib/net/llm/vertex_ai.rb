# frozen_string_literal: true

module Net
  module Llm
    class VertexAI
      attr_reader :project_id, :region, :model, :http

      def initialize(project_id:, region:, model: "claude-opus-4-5@20251101", http: Net::Llm.http)
        @project_id = project_id
        @region = region
        @model = model
        @http = http
      end

      def messages(messages, system: nil, max_tokens: 1024, tools: nil, &block)
        payload = build_payload(messages, system, max_tokens, tools, block_given?)

        if block_given?
          stream_request(payload, &block)
        else
          post_request(payload)
        end
      end

      private

      def build_payload(messages, system, max_tokens, tools, stream)
        payload = {
          anthropic_version: "vertex-2023-10-16",
          max_tokens: max_tokens,
          messages: messages,
          stream: stream
        }
        payload[:system] = system if system
        payload[:tools] = tools if tools
        payload
      end

      def endpoint
        "https://#{region}-aiplatform.googleapis.com/v1/projects/#{project_id}/locations/#{region}/publishers/anthropic/models/#{model}:rawPredict"
      end

      def headers
        { "Authorization" => "Bearer #{access_token}" }
      end

      def access_token
        @access_token ||= `gcloud auth application-default print-access-token`.strip
      end

      def post_request(payload)
        handle_response(http.post(endpoint, headers: headers, body: payload))
      end

      def handle_response(response)
        if response.is_a?(Net::HTTPSuccess)
          JSON.parse(response.body)
        else
          { "code" => response.code, "body" => response.body }
        end
      end

      def stream_request(payload, &block)
        http.post(endpoint, headers: headers, body: payload) do |response|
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
        buffer.replace(buffer[(event_end + 2)..] || "")

        event = {}
        event_data.split("\n").each do |line|
          if line.start_with?("event: ")
            event[:event] = line[7..]
          elsif line.start_with?("data: ")
            event[:data] = line[6..]
          elsif line == "data:"
            event[:data] = ""
          end
        end

        event
      end
    end
  end
end
