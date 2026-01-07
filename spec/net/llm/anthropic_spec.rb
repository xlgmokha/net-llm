# frozen_string_literal: true

RSpec.describe Net::Llm::Anthropic do
  subject(:client) do
    described_class.new(
      api_key: ENV.fetch("ANTHROPIC_API_KEY", "test-key")
    )
  end

  describe "#initialize" do
    it "sets default model" do
      expect(client.model).to eq("claude-sonnet-4-20250514")
    end

    it "allows custom model" do
      custom = described_class.new(
        api_key: ENV.fetch("ANTHROPIC_API_KEY", "test-key"),
        model: "claude-3-opus-20240229"
      )
      expect(custom.model).to eq("claude-3-opus-20240229")
    end
  end

  describe "#messages" do
    let(:messages) { [{ role: "user", content: "Hello" }] }

    context "without streaming", :vcr do
      it "POST /v1/messages" do
        result = client.messages(messages)

        expect(result["content"]).not_to be_empty
        expect(result["role"]).to eq("assistant")
      end
    end

    context "with streaming", :vcr do
      it "yields SSE events to the block" do
        results = []
        client.messages(messages) { |event| results << event }

        expect(results).not_to be_empty
        expect(results.last["type"]).to eq("message_stop")
      end
    end

    context "with system prompt", :vcr do
      it "includes system in request" do
        result = client.messages(messages, system: "You are a helpful assistant.")

        expect(result["content"]).not_to be_empty
      end
    end

    context "with tools", :vcr do
      let(:tools) do
        [{
          name: "get_weather",
          description: "Get weather for a city",
          input_schema: {
            type: "object",
            properties: { city: { type: "string" } },
            required: ["city"]
          }
        }]
      end

      it "POST /v1/messages with tools" do
        messages = [{ role: "user", content: "What is the weather in Tokyo?" }]
        result = client.messages(messages, tools: tools)

        expect(result["content"]).not_to be_empty
        expect(result["stop_reason"]).to eq("tool_use")
      end
    end

    context "error handling" do
      it "returns error hash on HTTP failure" do
        bad_client = described_class.new(api_key: "invalid-key")
        stub_request(:post, "https://api.anthropic.com/v1/messages")
          .to_return(status: 401, body: "Unauthorized")

        result = bad_client.messages(messages)
        expect(result["code"]).to eq("401")
        expect(result["body"]).to eq("Unauthorized")
      end
    end
  end
end
