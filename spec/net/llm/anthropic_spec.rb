# frozen_string_literal: true

RSpec.describe Net::Llm::Anthropic do
  let(:api_key) { "test-key" }
  let(:client) { described_class.new(api_key: api_key) }

  describe "#initialize" do
    it "sets default model" do
      expect(client.model).to eq("claude-3-5-sonnet-20241022")
    end

    it "allows custom model" do
      custom_client = described_class.new(api_key: api_key, model: "claude-3-opus-20240229")
      expect(custom_client.model).to eq("claude-3-opus-20240229")
    end
  end

  describe "#messages" do
    let(:messages) { [{ role: "user", content: "Hello" }] }

    context "without streaming" do
      let(:response_body) do
        {
          id: "msg_123",
          type: "message",
          role: "assistant",
          content: [{ type: "text", text: "Hi there!" }],
          model: "claude-3-5-sonnet-20241022",
          stop_reason: "end_turn"
        }.to_json
      end

      it "makes a POST request to /v1/messages" do
        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .with(
            headers: {
              "x-api-key" => api_key,
              "anthropic-version" => "2023-06-01",
              "Content-Type" => "application/json"
            },
            body: hash_including(
              model: "claude-3-5-sonnet-20241022",
              max_tokens: 1024,
              messages: messages,
              stream: false
            )
          )
          .to_return(status: 200, body: response_body)

        result = client.messages(messages)
        expect(result["content"][0]["text"]).to eq("Hi there!")
      end

      it "includes system prompt when provided" do
        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .with(body: hash_including(system: "You are helpful"))
          .to_return(status: 200, body: response_body)

        client.messages(messages, system: "You are helpful")
      end

      it "includes tools when provided" do
        tools = [{ name: "get_weather", description: "Get weather" }]

        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .with(body: hash_including(tools: tools))
          .to_return(status: 200, body: response_body)

        client.messages(messages, tools: tools)
      end

      it "allows custom max_tokens" do
        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .with(body: hash_including(max_tokens: 2048))
          .to_return(status: 200, body: response_body)

        client.messages(messages, max_tokens: 2048)
      end

      it "raises on HTTP error" do
        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .to_return(status: 401, body: "Unauthorized")

        result = client.messages(messages)
        expect(result["code"]).to eq("401")
        expect(result["body"]).to eq("Unauthorized")
      end
    end

    context "with streaming" do
      it "yields SSE events to the block" do
        sse_events = [
          "event: message_start\ndata: {\"type\":\"message_start\"}\n\n",
          "event: content_block_delta\ndata: {\"type\":\"content_block_delta\",\"delta\":{\"type\":\"text_delta\",\"text\":\"H\"}}\n\n",
          "event: content_block_delta\ndata: {\"type\":\"content_block_delta\",\"delta\":{\"type\":\"text_delta\",\"text\":\"i\"}}\n\n",
          "event: message_stop\ndata: {\"type\":\"message_stop\"}\n\n"
        ]
        response_body = sse_events.join

        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .with(body: hash_including(stream: true))
          .to_return(status: 200, body: response_body)

        results = []
        client.messages(messages) { |event| results << event }

        expect(results.size).to eq(4)
        expect(results[0]["type"]).to eq("message_start")
        expect(results[1]["delta"]["text"]).to eq("H")
        expect(results[2]["delta"]["text"]).to eq("i")
        expect(results[3]["type"]).to eq("message_stop")
      end
    end
  end
end
