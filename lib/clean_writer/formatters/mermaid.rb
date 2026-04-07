# frozen_string_literal: true

module CleanWriter
  module Formatters
    class Mermaid
      TYPE_SHAPES = {
        system:    ["[", "]"],
        mode:      ["([", "])"],
        component: ["[/", "/]"],
        service:   ["{{", "}}"],
        store:     ["[(", ")]"],
        theme:     ["[\\", "\\]"],
        motion:    [">", "]"],
        layout:    ["[", "]"],
        concern:   ["((", "))"]
      }.freeze

      TYPE_STYLES = {
        system:    "fill:#4ecdc4,stroke:#333,color:#000",
        mode:      "fill:#ff6b6b,stroke:#333,color:#fff",
        component: "fill:#45b7d1,stroke:#333,color:#000",
        service:   "fill:#96ceb4,stroke:#333,color:#000",
        store:     "fill:#ffeaa7,stroke:#333,color:#000",
        theme:     "fill:#dda0dd,stroke:#333,color:#000",
        motion:    "fill:#98d8c8,stroke:#333,color:#000",
        layout:    "fill:#f7dc6f,stroke:#333,color:#000"
      }.freeze

      def initialize(graph)
        @graph = graph
      end

      def render
        lines = ["flowchart TD"]
        ids = {}
        counter = 0

        # Nodes
        @graph.nodes.each do |node|
          id = "n#{counter += 1}"
          ids[node[:name]] = id
          open_b, close_b = TYPE_SHAPES[node[:type]] || ["[", "]"]
          lines << "  #{id}#{open_b}\"#{node[:name]}\"#{close_b}"
        end

        lines << ""

        # Edges
        @graph.edges.each do |edge|
          from_id = ids[edge[:from]]
          to_id = ids[edge[:to]]
          next unless from_id && to_id

          if edge[:type] == :depends_on
            label = edge[:label] ? "|#{edge[:label]}|" : ""
            lines << "  #{from_id} -->#{label} #{to_id}"
          else
            label = edge[:label] ? "|#{edge[:label]}|" : ""
            lines << "  #{from_id} -.->#{label} #{to_id}"
          end
        end

        lines << ""

        # Styles
        @graph.nodes.each_with_index do |node, _i|
          id = ids[node[:name]]
          style = TYPE_STYLES[node[:type]]
          lines << "  style #{id} #{style}" if style
        end

        lines.join("\n")
      end
    end
  end
end
