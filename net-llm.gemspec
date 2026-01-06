# frozen_string_literal: true

require_relative "lib/net/llm/version"

Gem::Specification.new do |spec|
  spec.name = "net-llm"
  spec.version = Net::Llm::VERSION
  spec.authors = ["mo khan"]
  spec.email = ["mo@mokhan.ca"]

  spec.summary = "Ruby client for OpenAI, Ollama, and Anthropic LLM APIs"
  spec.description = "A minimal Ruby gem providing interfaces to connect to OpenAI, Ollama, and Anthropic (Claude) LLM APIs"
  spec.homepage = "https://src.mokhan.ca/xlgmokha/net-llm/"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://src.mokhan.ca/xlgmokha/net-llm/"
  spec.metadata["changelog_uri"] = "https://src.mokhan.ca/xlgmokha/net-llm/blob/main/CHANGELOG.md.html"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "json", "~> 2.0"
  spec.add_dependency "net-hippie", "~> 1.0"
  spec.add_dependency "uri", "~> 1.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "vcr", "~> 6.0"
  spec.add_development_dependency "webmock", "~> 3.0"
end
