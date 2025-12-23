# frozen_string_literal: true

module Net
  module Llm
    class Ollama
      attr_reader :host, :model, :http

      def initialize(host: "localhost:11434", model: "gpt-oss", http: Net::Llm.http)
        @host = host
        @model = model
        @http = http
      end

      def chat(messages, tools = [], &block)
        url = build_url("/api/chat")
        payload = { model: model, messages: messages, stream: block_given? }
        payload[:tools] = tools unless tools.empty?

        if block_given?
          stream_request(url, payload, &block)
        else
          post_request(url, payload)
        end
      end

      def generate(prompt, &block)
        url = build_url("/api/generate")
        payload = { model: model, prompt: prompt, stream: block_given? }

        if block_given?
          stream_request(url, payload, &block)
        else
          post_request(url, payload)
        end
      end

      def embeddings(input)
        post_request(build_url("/api/embed"), { model: model, input: input })
      end

      def tags
        get_request(build_url("/api/tags"))
      end

      def show(name)
        post_request(build_url("/api/show"), { name: name })
      end

      private

      def build_url(path)
        base = host.start_with?("http://", "https://") ? host : "http://#{host}"
        "#{base}#{path}"
      end

      def get_request(url)
        handle_response(http.get(url))
      end

      def post_request(url, payload)
        handle_response(http.post(url, body: payload))
      end

      def handle_response(response)
        if response.is_a?(Net::HTTPSuccess)
          JSON.parse(response.body)
        else
          {
            "code" => response.code,
            "body" => response.body
          }
        end
      end

      def stream_request(url, payload, &block)
        http.post(url, body: payload) do |response|
          raise "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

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
