# frozen_string_literal: true

RSpec.describe Net::Llm::Ollama do
  let(:host) { "localhost:11434" }
  let(:model) { "llama2" }
  let(:client) { described_class.new(host: host, model: model) }

  describe "#initialize" do
    it "sets default host" do
      default_client = described_class.new
      expect(default_client.host).to eq("localhost:11434")
    end

    it "sets default model" do
      default_client = described_class.new
      expect(default_client.model).to eq("llama2")
    end

    it "allows custom host" do
      custom_client = described_class.new(host: "ollama.example.com:11434")
      expect(custom_client.host).to eq("ollama.example.com:11434")
    end

    it "allows custom model" do
      custom_client = described_class.new(model: "codellama")
      expect(custom_client.model).to eq("codellama")
    end
  end

  describe "#chat" do
    let(:messages) { [{ role: "user", content: "Hello" }] }

    context "without streaming" do
      let(:response_body) { { message: { content: "Hi" }, done: true }.to_json }

      it "makes a POST request to /api/chat" do
        stub_request(:post, "http://localhost:11434/api/chat")
          .with(
            headers: {
              "Accept" => "application/json",
              "Content-Type" => "application/json"
            },
            body: hash_including(
              model: "llama2",
              messages: messages,
              stream: false
            )
          )
          .to_return(status: 200, body: response_body)

        result = client.chat(messages)
        expect(result["message"]["content"]).to eq("Hi")
        expect(result["done"]).to eq(true)
      end

      it "raises on HTTP error" do
        stub_request(:post, "http://localhost:11434/api/chat")
          .to_return(status: 500, body: "Server error")

        result = client.chat(messages)
        expect(result["code"]).to eq("500")
        expect(result["body"]).to eq("Server error")
      end

      it "includes tools in request when provided" do
        tools = [{
          type: "function",
          function: {
            name: "get_weather",
            description: "Get weather for a city",
            parameters: {
              type: "object",
              properties: {
                city: { type: "string" }
              },
              required: ["city"]
            }
          }
        }]
        response_body = { message: { content: "Weather data", tool_calls: [] }, done: true }.to_json

        stub_request(:post, "http://localhost:11434/api/chat")
          .with(
            body: hash_including(
              model: "llama2",
              messages: messages,
              tools: tools,
              stream: false
            )
          )
          .to_return(status: 200, body: response_body)

        result = client.chat(messages, tools)
        expect(result["message"]["content"]).to eq("Weather data")
      end

      it "omits tools from request when empty array provided" do
        stub_request(:post, "http://localhost:11434/api/chat")
          .with { |req|
            body = JSON.parse(req.body)
            body["model"] == "llama2" &&
            body["stream"] == false &&
            !body.key?("tools")
          }
          .to_return(status: 200, body: { message: { content: "Hi" }, done: true }.to_json)

        result = client.chat(messages, [])
        expect(result["message"]["content"]).to eq("Hi")
      end
    end

    context "with streaming" do
      it "yields each chunk to the block" do
        chunks = [
          { message: { content: "H" }, done: false }.to_json,
          { message: { content: "i" }, done: false }.to_json,
          { message: { content: "" }, done: true }.to_json
        ]
        response_body = chunks.join("\n") + "\n"

        stub_request(:post, "http://localhost:11434/api/chat")
          .with(body: hash_including(stream: true))
          .to_return(status: 200, body: response_body)

        results = []
        client.chat(messages) { |chunk| results << chunk }

        expect(results.size).to eq(3)
        expect(results[0]["message"]["content"]).to eq("H")
        expect(results[1]["message"]["content"]).to eq("i")
        expect(results[2]["done"]).to eq(true)
      end

      it "includes tools in streaming request when provided" do
        tools = [{
          type: "function",
          function: {
            name: "get_weather",
            description: "Get weather for a city",
            parameters: {
              type: "object",
              properties: {
                city: { type: "string" }
              }
            }
          }
        }]
        chunks = [
          { message: { content: "Checking weather" }, done: false }.to_json,
          { message: { content: "" }, done: true }.to_json
        ]
        response_body = chunks.join("\n") + "\n"

        stub_request(:post, "http://localhost:11434/api/chat")
          .with(
            body: hash_including(
              model: "llama2",
              messages: messages,
              tools: tools,
              stream: true
            )
          )
          .to_return(status: 200, body: response_body)

        results = []
        client.chat(messages, tools) { |chunk| results << chunk }

        expect(results.size).to eq(2)
        expect(results[0]["message"]["content"]).to eq("Checking weather")
      end
    end
  end

  describe "#generate" do
    let(:prompt) { "Write a poem" }

    context "without streaming" do
      let(:response_body) { { response: "Roses are red", done: true }.to_json }

      it "makes a POST request to /api/generate" do
        stub_request(:post, "http://localhost:11434/api/generate")
          .with(
            headers: {
              "Accept" => "application/json",
              "Content-Type" => "application/json"
            },
            body: hash_including(
              model: "llama2",
              prompt: prompt,
              stream: false
            )
          )
          .to_return(status: 200, body: response_body)

        result = client.generate(prompt)
        expect(result["response"]).to eq("Roses are red")
      end
    end

    context "with streaming" do
      it "yields each chunk to the block" do
        chunks = [
          { response: "R" }.to_json,
          { response: "oses", done: true }.to_json
        ]
        response_body = chunks.join("\n") + "\n"

        stub_request(:post, "http://localhost:11434/api/generate")
          .with(body: hash_including(stream: true))
          .to_return(status: 200, body: response_body)

        results = []
        client.generate(prompt) { |chunk| results << chunk }

        expect(results.size).to eq(2)
        expect(results[0]["response"]).to eq("R")
        expect(results[1]["done"]).to eq(true)
      end
    end
  end

  describe "#embeddings" do
    let(:input) { "Hello world" }
    let(:response_body) { { embeddings: [[0.1, 0.2, 0.3]] }.to_json }

    it "makes a POST request to /api/embed" do
      stub_request(:post, "http://localhost:11434/api/embed")
        .with(
          headers: {
            "Accept" => "application/json",
            "Content-Type" => "application/json"
          },
          body: hash_including(
            model: "llama2",
            input: input
          )
        )
        .to_return(status: 200, body: response_body)

      result = client.embeddings(input)
      expect(result["embeddings"]).to eq([[0.1, 0.2, 0.3]])
    end
  end

  describe "#tags" do
    let(:response_body) { { models: [{ name: "llama2" }] }.to_json }

    it "makes a GET request to /api/tags" do
      stub_request(:get, "http://localhost:11434/api/tags")
        .with(headers: { "Accept" => "application/json" })
        .to_return(status: 200, body: response_body)

      result = client.tags
      expect(result["models"]).to be_an(Array)
      expect(result["models"][0]["name"]).to eq("llama2")
    end
  end

  describe "#show" do
    let(:model_name) { "llama2" }
    let(:response_body) { { modelfile: "FROM llama2" }.to_json }

    it "makes a POST request to /api/show" do
      stub_request(:post, "http://localhost:11434/api/show")
        .with(
          headers: {
            "Accept" => "application/json",
            "Content-Type" => "application/json"
          },
          body: hash_including(name: model_name)
        )
        .to_return(status: 200, body: response_body)

      result = client.show(model_name)
      expect(result["modelfile"]).to eq("FROM llama2")
    end
  end
end
