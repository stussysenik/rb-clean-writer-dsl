# frozen_string_literal: true

module CleanWriter
  module Formatters
    class Terminal
      def initialize(graph)
        @graph = graph
      end

      def render
        lines = []
        lines << "=== Clean Writer System Graph ==="
        lines << ""

        nodes_by_type = @graph.nodes.group_by { |n| n[:type] }
        nodes_by_type.each do |type, nodes|
          lines << "--- #{type.to_s.upcase}S ---"
          nodes.each do |node|
            lines << "  #{node[:name]}"
          end
          lines << ""
        end

        lines << "--- EDGES ---"
        @graph.edges.each do |edge|
          label = edge[:label] ? " (#{edge[:label]})" : ""
          arrow = edge[:type] == :depends_on ? "-->" : "~~>"
          lines << "  #{edge[:from]} #{arrow} #{edge[:to]}#{label}"
        end

        lines.join("\n")
      end

      def render_blast_radius(result)
        lines = []
        lines << "=== Blast Radius: #{result[:target]} (#{result[:type]}) ==="
        lines << ""
        lines << "Direct (#{result[:directly_affected].size}):"
        result[:directly_affected].each do |dep|
          lines << "  #{dep[:relationship]} #{dep[:name]} (#{dep[:type]})"
        end
        lines << ""
        lines << "Transitive (#{result[:transitively_affected].size}):"
        result[:transitively_affected].each do |name|
          lines << "  #{name}"
        end
        lines << ""
        lines << "Total blast radius: #{result[:total_blast_radius]} definitions affected"
        lines.join("\n")
      end

      def render_query(results)
        lines = []
        lines << "=== Query Results ==="
        lines << ""
        results.each_with_index do |r, i|
          lines << "#{i + 1}. #{r[:name]} (#{r[:type]}, score: #{r[:score]})"
          lines << "   #{r[:purpose]}" if r[:purpose]
          lines << "   file: #{r[:file]}" if r[:file]
        end
        lines.join("\n")
      end
    end
  end
end
