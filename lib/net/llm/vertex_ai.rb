# frozen_string_literal: true

module Net
  module Llm
    class VertexAI
      attr_reader :project_id, :region, :model

      def initialize(project_id:, region:, model: "claude-opus-4-5@20251101", http: Net::Llm.http)
        @project_id = project_id
        @region = region
        @model = model
        @claude = Claude.new(
          endpoint: "https://#{region}-aiplatform.googleapis.com/v1/projects/#{project_id}/locations/#{region}/publishers/anthropic/models/#{model}:rawPredict",
          headers: -> { { "Authorization" => "Bearer #{access_token}" } },
          http: http,
          anthropic_version: "vertex-2023-10-16"
        )
      end

      def messages(...) = @claude.messages(...)
      def fetch(...) = @claude.fetch(...)

      private

      def access_token
        @access_token ||= `gcloud auth application-default print-access-token`.strip
      end
    end
  end
end
