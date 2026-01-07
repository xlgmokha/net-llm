# frozen_string_literal: true

require "vcr"

VCR.configure do |config|
  config.cassette_library_dir = "spec/fixtures"
  config.hook_into :webmock
  config.configure_rspec_metadata!
  config.filter_sensitive_data("<ANTHROPIC_API_KEY>") { |i| i.request.headers["X-Api-Key"]&.first }
  config.filter_sensitive_data("<BEARER_TOKEN>") { |i| i.request.headers["Authorization"]&.first }
  config.filter_sensitive_data("<GCP_PROJECT>") { ENV.fetch("GOOGLE_CLOUD_PROJECT", "test-project") }
end
