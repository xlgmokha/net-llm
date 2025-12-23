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

      it "includes tools", :vcr do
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

        results = []
        messages = [{ role: "user", content: "What is the weather for New York city?" }]
        client.chat(messages, tools) { |chunk| results << chunk }

        expect(results).to match_array([
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.481641057Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "We"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.503077697Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " have"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.524275577Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " a"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.545633098Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " tool"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.566915517Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " function"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.588397603Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " get"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.609964659Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "_weather"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.631305078Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "."}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.652867676Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " The"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.674240075Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " user"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.695760053Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " asks"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.71723216Z", "message" => {"role" => "assistant", "content" => "", "thinking" => ":"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.738721269Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " \""}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.760194418Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "What"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.782239397Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " is"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.804483301Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " the"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.826510957Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " weather"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.848290404Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " for"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.870277052Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " New"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.891559321Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " York"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.912660518Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " city"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.934175527Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "?\""}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.955522548Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " We"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.976710579Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " need"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:29.998294858Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " to"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.019524117Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " call"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.040632768Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " the"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.062132187Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " function"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.083688533Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "."}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.104912341Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " Provide"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.126506319Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " arguments"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.147899176Z", "message" => {"role" => "assistant", "content" => "", "thinking" => ":"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.169298917Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " city"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.190979688Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "=\""}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.213552523Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "New"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.234882782Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " York"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.256257546Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "\"."}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.277533272Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " Then"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.298835529Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " output"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.320181548Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " the"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.341659196Z", "message" => {"role" => "assistant", "content" => "", "thinking" => " result"}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.363157332Z", "message" => {"role" => "assistant", "content" => "", "thinking" => "."}, "done" => false},
          {"model" => "gpt-oss", "created_at" => "2025-12-23T23:02:30.834167383Z", "message" => {"role" => "assistant", "content" => "", "tool_calls" => [{"id" => "call_t81u3wss", "function" => {"index" => 0, "name" => "get_weather", "arguments" => {"city" => "New York"}}}]}, "done" => true, "done_reason" => "stop", "total_duration" => 1621481172, "load_duration" => 101376342, "prompt_eval_count" => 129, "prompt_eval_duration" => 100474990, "eval_count" => 67, "eval_duration" => 1402407907}
        ])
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
