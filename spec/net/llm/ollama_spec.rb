# frozen_string_literal: true

RSpec.describe Net::Llm::Ollama do
  subject(:client) { described_class.new }

  describe "#chat" do
    let(:messages) { [{ role: "user", content: "Hello" }] }

    context "without streaming" do
      it "POST /api/chat", :vcr do
        result = client.chat(messages)

        expect(result["message"]["content"]).to eq("Hello! How can I help you today?")
        expect(result["done"]).to eq(true)
      end

      it "raises on HTTP error" do
        stub_request(:post, "http://localhost:11434/api/chat")
          .to_return(status: 500, body: "Server error")

        result = client.chat(messages)
        expect(result["code"]).to eq("500")
        expect(result["body"]).to eq("Server error")
      end

      it "POST /api/chat with tools", :vcr do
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

        messages = [{ role: "user", content: "What is the weather for New York city?" }]
        result = client.chat(messages, tools)

        expect(result).not_to be_nil
        expect(result["model"]).to eq("gpt-oss")
        expect(result["created_at"]).not_to be_empty
        expect(result["done"]).to be(true)
        expect(result["done_reason"]).to eq("stop")
        expect(result["message"]).to eq({
          "role" => "assistant",
          "content" => "",
          "thinking" => "User asks for weather in New York city. We can call get_weather.",
          "tool_calls" => [{
            "id" => "call_z382j2c3",
            "function" => {
              "index" => 0,
              "name" => "get_weather",
              "arguments" => {
                "city" => "New York"
              }}
          }]
        })
      end

      it "omits tools from request when empty array provided" do
        stub_request(:post, "http://localhost:11434/api/chat")
          .with { |req|
            body = JSON.parse(req.body)
            body["model"] == "gpt-oss" &&
              body["stream"] == false &&
              !body.key?("tools")
          }
            .to_return(status: 200, body: { message: { content: "Hi" }, done: true }.to_json)

          result = client.chat(messages, [])
          expect(result["message"]["content"]).to eq("Hi")
      end
    end

    context "with streaming" do
      it "yields each chunk to the block", :vcr do
        results = []
        client.chat(messages) { |chunk| results << chunk }

        expect(results).to match_array([
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.067169123Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "We"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.088628857Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " need"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.110277238Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " to"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.131673311Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " respond"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.153229608Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " to"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.174795132Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " a"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.196327623Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " greeting"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.218504501Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "."}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.239647938Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " Probably"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.26142463Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " just"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.28283973Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " a"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.304284706Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " friendly"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.325865659Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " greeting"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.347317348Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " back"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.369709382Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "."}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.52273047Z", "message" => {"role" => "assistant", "content" => "Hello"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.544154958Z", "message" => {"role" => "assistant", "content" => "!"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.565550401Z", "message" => {"role" => "assistant", "content" => " How"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.586855583Z", "message" => {"role" => "assistant", "content" => " can"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.608626505Z", "message" => {"role" => "assistant", "content" => " I"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.630033709Z", "message" => {"role" => "assistant", "content" => " help"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.651348891Z", "message" => {"role" => "assistant", "content" => " you"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.672703566Z", "message" => {"role" => "assistant", "content" => " today"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.694059765Z", "message" => {"role" => "assistant", "content" => "?"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T22:54:10.715377561Z", "message" => {"role" => "assistant", "content" => ""}, "done" => true, "done_reason" => "stop", "total_duration" => 932816840, "load_duration" => 112096225, "prompt_eval_count" => 68, "prompt_eval_duration" => 104278159, "eval_count" => 34, "eval_duration" => 704053402}
        ])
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
              model: "gpt-oss",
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
    context "without streaming" do
      it "POST /api/generate", :vcr do
        result = client.generate("Write a poem")

        expect(result["context"]).to_not be_empty
        expect(result["created_at"]).to_not be_empty
        expect(result["done"]).to be(true)
        expect(result["done_reason"]).to eq("stop")
        expect(result["model"]).to eq("gpt-oss")
        expect(result["response"]).to start_with("**Silicon Leaves**")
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
        client.generate("Write a poem") { |chunk| results << chunk }

        expect(results.size).to eq(2)
        expect(results[0]["response"]).to eq("R")
        expect(results[1]["done"]).to eq(true)
      end
    end
  end

  describe "#embeddings", :vcr do
    it "POST /api/embed", :vcr do
      result = client.embeddings("Hello world")
      expect(result).to eq({"code" => "501", "body" => "{\"error\":\"this model does not support embeddings\"}"})
    end
  end

  describe "#tags" do
    it "GET /api/tags", :vcr do
      result = client.tags

      expect(result["models"]).to be_an(Array)
      expect(result["models"][0]["name"]).to eq("devstral-2:123b")
    end
  end

  describe "#show" do
    let(:model_name) { "gpt-oss" }

    it "POST /api/show", :vcr do
      result = client.show(model_name)

      expect(result["license"]).to_not be_nil
      expect(result["license"]).to_not be_empty
      expect(result["modelfile"]).to_not be_empty
      expect(result["parameters"]).to eq("temperature                    1")
      expect(result["template"]).to_not be_empty
      expect(result["details"]).to eq({
        "parent_model" => "",
        "format" => "gguf",
        "family" => "gptoss",
        "families" => ["gptoss"],
        "parameter_size" => "20.9B",
        "quantization_level" => "MXFP4"
      })
      expect(result["model_info"]).to eq({
        "general.architecture" => "gptoss",
        "general.file_type" => 4,
        "general.parameter_count" => 20914757184,
        "general.quantization_version" => 2,
        "gptoss.attention.head_count" => 64,
        "gptoss.attention.head_count_kv" => 8,
        "gptoss.attention.key_length" => 64,
        "gptoss.attention.layer_norm_rms_epsilon" => 1.0e-05,
        "gptoss.attention.sliding_window" => 128,
        "gptoss.attention.value_length" => 64,
        "gptoss.block_count" => 24,
        "gptoss.context_length" => 131072,
        "gptoss.embedding_length" => 2880,
        "gptoss.expert_count" => 32,
        "gptoss.expert_used_count" => 4,
        "gptoss.feed_forward_length" => 2880,
        "gptoss.rope.freq_base" => 150000,
        "gptoss.rope.scaling.factor" => 32,
        "gptoss.rope.scaling.original_context_length" => 4096,
        "tokenizer.ggml.add_bos_token" => false,
        "tokenizer.ggml.add_eos_token" => false,
        "tokenizer.ggml.add_padding_token" => false,
        "tokenizer.ggml.bos_token_id" => 199998,
        "tokenizer.ggml.eos_token_id" => 199999,
        "tokenizer.ggml.eos_token_ids" => nil,
        "tokenizer.ggml.merges" => nil,
        "tokenizer.ggml.model" => "gpt2",
        "tokenizer.ggml.padding_token_id" => 199999,
        "tokenizer.ggml.pre" => "default",
        "tokenizer.ggml.scores" => nil,
        "tokenizer.ggml.token_type" => nil,
        "tokenizer.ggml.tokens" => nil
      })
      expect(result["capabilities"]).to match_array(["completion", "tools", "thinking"])
      expect(result["modified_at"]).to eq("2025-12-01T17:04:25.989063821-07:00")
      expect(result["tensors"]).to_not be_empty
    end
  end
end
