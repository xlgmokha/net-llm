# frozen_string_literal: true

module Net
  module Llm
    class Ollama
      attr_reader :host, :model

      def initialize(host: "localhost:11434", model: "llama2")
        @host = host
        @model = model
      end

      def chat(messages, &block)
        uri = build_uri("/api/chat")
        payload = { model: model, messages: messages, stream: block_given? }

        if block_given?
          stream_request(uri, payload, &block)
        else
          post_request(uri, payload)
        end
      end

      def generate(prompt, &block)
        uri = build_uri("/api/generate")
        payload = { model: model, prompt: prompt, stream: block_given? }

        if block_given?
          stream_request(uri, payload, &block)
        else
          post_request(uri, payload)
        end
      end

      def embeddings(input)
        uri = build_uri("/api/embed")
        payload = { model: model, input: input }
        post_request(uri, payload)
      end

      def tags
        uri = build_uri("/api/tags")
        get_request(uri)
      end

      def show(name)
        uri = build_uri("/api/show")
        payload = { name: name }
        post_request(uri, payload)
      end

      private

      def build_uri(path)
        base = host.start_with?("http://", "https://") ? host : "http://#{host}"
        URI("#{base}#{path}")
      end

      def get_request(uri)
        http = Net::HTTP.new(uri.hostname, uri.port)
        http.use_ssl = uri.scheme == "https"
        request = Net::HTTP::Get.new(uri)
        request["Accept"] = "application/json"

        response = http.start { |h| h.request(request) }
        raise "HTTP #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end

      def post_request(uri, payload)
        http = Net::HTTP.new(uri.hostname, uri.port)
        http.use_ssl = uri.scheme == "https"
        request = Net::HTTP::Post.new(uri)
        request["Accept"] = "application/json"
        request["Content-Type"] = "application/json"
        request.body = payload.to_json

        response = http.start { |h| h.request(request) }
        raise "HTTP #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      end

      def stream_request(uri, payload, &block)
        http = Net::HTTP.new(uri.hostname, uri.port)
        http.use_ssl = uri.scheme == "https"
        http.read_timeout = 3600

        request = Net::HTTP::Post.new(uri)
        request["Accept"] = "application/json"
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

              while (message = extract_message(buffer))
                next if message.empty?

                json = JSON.parse(message)
                block.call(json)

                break if json["done"]
              end
            end
          end
        end
      end

      def extract_message(buffer)
        message_end = buffer.index("\n")
        return nil unless message_end

        message = buffer[0...message_end]
        buffer.replace(buffer[(message_end + 1)..-1] || "")
        message
      end
    end
  end
end
