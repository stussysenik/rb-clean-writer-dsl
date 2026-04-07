# frozen_string_literal: true

require "set"

module CleanWriter
  class Graph
    def initialize(registry)
      @registry = registry
    end

    def blast_radius(name)
      target = @registry.find(name.to_sym) || @registry.find_by_keyword(name.to_s).first
      return { error: "Not found: #{name}" } unless target

      target_name = target.name

      directly_affected = find_dependents(target_name)
      transitively_affected = Set.new
      queue = directly_affected.map { |d| d[:name] }

      while (current = queue.shift)
        next if transitively_affected.include?(current)
        transitively_affected << current
        find_dependents(current).each do |dep|
          queue << dep[:name] unless transitively_affected.include?(dep[:name])
        end
      end

      {
        target: target_name,
        type: type_label(target),
        directly_affected: directly_affected,
        transitively_affected: transitively_affected.to_a,
        total_blast_radius: (directly_affected.map { |d| d[:name] } + transitively_affected.to_a).uniq.size
      }
    end

    def edges
      @registry.all_flat.flat_map do |_key, definition|
        next [] unless definition.respond_to?(:_dependencies) && definition._dependencies

        deps = definition._dependencies.map do |dep|
          { from: definition.name, to: dep[:target], type: :depends_on, label: dep[:for] }
        end

        touches = if definition.respond_to?(:_touches) && definition._touches
                    definition._touches.map do |t|
                      { from: definition.name, to: t[:target], type: :touches, label: t[:updates] || t[:via] }
                    end
                  else
                    []
                  end

        deps + touches
      end
    end

    def nodes
      @registry.all_flat.map do |_key, definition|
        { name: definition.name, type: type_label(definition) }
      end
    end

    def to_mermaid
      Formatters::Mermaid.new(self).render
    end

    def to_json
      Formatters::Json.new(self).render
    end

    def to_terminal
      Formatters::Terminal.new(self).render
    end

    private

    def find_dependents(target_name)
      @registry.all_flat.map do |_key, definition|
        next unless definition.respond_to?(:_dependencies) && definition._dependencies
        next unless definition.respond_to?(:_touches) && definition._touches

        is_dep = definition._dependencies.any? { |d| d[:target] == target_name }
        is_touch = definition._touches.any? { |t| t[:target] == target_name }

        if is_dep || is_touch
          { name: definition.name, type: type_label(definition), relationship: is_dep ? :depends_on : :touches }
        end
      end.compact
    end

    def type_label(definition)
      case definition
      when Class
        if definition < DSL::Mode then :mode
        elsif definition < DSL::Component then :component
        elsif definition < DSL::Service then :service
        elsif definition < DSL::Store then :store
        elsif definition < DSL::Theme then :theme
        elsif definition < DSL::Motion then :motion
        elsif definition < DSL::Layout then :layout
        elsif definition < DSL::System then :system
        else :unknown
        end
      when DSL::Concern then :concern
      else :unknown
      end
    end
  end
end
