# frozen_string_literal: true

require "json"

module CleanWriter
  module Formatters
    class Json
      def initialize(graph)
        @graph = graph
      end

      def render
        JSON.pretty_generate({
          nodes: @graph.nodes,
          edges: @graph.edges.map { |e| e.transform_values(&:to_s) }
        })
      end
    end
  end
end
