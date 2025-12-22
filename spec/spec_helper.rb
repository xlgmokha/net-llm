# frozen_string_literal: true

require "net/llm"
require "webmock/rspec"
require_relative "support/vcr"

RSpec.configure do |config|
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
