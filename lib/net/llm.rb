# frozen_string_literal: true

require_relative "llm/version"
require_relative "llm/openai"
require_relative "llm/ollama"
require_relative "llm/anthropic"
require "net/hippie"
require "json"

module Net
  module Llm
    class Error < StandardError; end
  end
end
