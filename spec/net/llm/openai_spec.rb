# frozen_string_literal: true

RSpec.describe Net::Llm::OpenAI do
  let(:api_key) { "test-key" }
  let(:client) { described_class.new(api_key: api_key) }

  describe "#initialize" do
    it "sets default base_url" do
      expect(client.base_url).to eq("https://api.openai.com/v1")
    end

    it "sets default model" do
      expect(client.model).to eq("gpt-4o-mini")
    end

    it "allows custom base_url" do
      custom_client = described_class.new(api_key: api_key, base_url: "https://custom.com/v1")
      expect(custom_client.base_url).to eq("https://custom.com/v1")
    end

    it "allows custom model" do
      custom_client = described_class.new(api_key: api_key, model: "gpt-4")
      expect(custom_client.model).to eq("gpt-4")
    end
  end

  describe "#chat" do
    let(:messages) { [{ role: "user", content: "Hello" }] }
    let(:tools) { [] }
    let(:response_body) { { choices: [{ message: { content: "Hi" } }] }.to_json }

    it "makes a POST request to chat/completions" do
      stub_request(:post, "https://api.openai.com/v1/chat/completions")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          },
          body: hash_including(
            model: "gpt-4o-mini",
            messages: messages,
            tools: tools,
            tool_choice: "auto"
          )
        )
        .to_return(status: 200, body: response_body)

      result = client.chat(messages, tools)
      expect(result["choices"][0]["message"]["content"]).to eq("Hi")
    end

    it "raises on HTTP error" do
      stub_request(:post, "https://api.openai.com/v1/chat/completions")
        .to_return(status: 401, body: "Unauthorized")

      result = client.chat(messages, tools)
      expect(result["code"]).to eq("401")
      expect(result["body"]).to eq("Unauthorized")
    end
  end

  describe "#models" do
    let(:response_body) { { data: [{ id: "gpt-4o-mini" }] }.to_json }

    it "makes a GET request to models" do
      stub_request(:get, "https://api.openai.com/v1/models")
        .with(headers: { "Authorization" => "Bearer #{api_key}" })
        .to_return(status: 200, body: response_body)

      result = client.models
      expect(result["data"]).to be_an(Array)
      expect(result["data"][0]["id"]).to eq("gpt-4o-mini")
    end

    it "raises on HTTP error" do
      stub_request(:get, "https://api.openai.com/v1/models")
        .to_return(status: 500, body: "Server error")

      result = client.models
      expect(result["code"]).to eq("500")
      expect(result["body"]).to eq("Server error")
    end
  end

  describe "#embeddings" do
    let(:input) { "Hello world" }
    let(:response_body) { { data: [{ embedding: [0.1, 0.2, 0.3] }] }.to_json }

    it "makes a POST request to embeddings" do
      stub_request(:post, "https://api.openai.com/v1/embeddings")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          },
          body: hash_including(
            model: "text-embedding-ada-002",
            input: input
          )
        )
        .to_return(status: 200, body: response_body)

      result = client.embeddings(input)
      expect(result["data"][0]["embedding"]).to eq([0.1, 0.2, 0.3])
    end

    it "allows custom model" do
      stub_request(:post, "https://api.openai.com/v1/embeddings")
        .with(body: hash_including(model: "text-embedding-3-small"))
        .to_return(status: 200, body: response_body)

      client.embeddings(input, model: "text-embedding-3-small")
    end

    it "raises on HTTP error" do
      stub_request(:post, "https://api.openai.com/v1/embeddings")
        .to_return(status: 400, body: "Bad request")

      result = client.embeddings(input)
      expect(result["code"]).to eq("400")
      expect(result["body"]).to eq("Bad request")
    end
  end
end
