# frozen_string_literal: true

RSpec.describe Net::Llm do
  it "has a version number" do
    expect(Net::Llm::VERSION).not_to be nil
  end
end
