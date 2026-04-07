# frozen_string_literal: true

require_relative "clean_writer/registry"
require_relative "clean_writer/dsl/base"
require_relative "clean_writer/dsl/ui_behavior"
require_relative "clean_writer/dsl/concern"
require_relative "clean_writer/dsl/system"
require_relative "clean_writer/dsl/component"
require_relative "clean_writer/dsl/service"
require_relative "clean_writer/dsl/store"
require_relative "clean_writer/dsl/mode"
require_relative "clean_writer/dsl/theme"
require_relative "clean_writer/dsl/motion"
require_relative "clean_writer/dsl/layout"
require_relative "clean_writer/query_engine"
require_relative "clean_writer/answer_engine"
require_relative "clean_writer/graph"
require_relative "clean_writer/formatters/terminal"
require_relative "clean_writer/formatters/json"
require_relative "clean_writer/formatters/mermaid"

module CleanWriter
  class << self
    def load_system
      Dir[File.join(__dir__, "system", "**", "*.rb")].sort.each { |f| load f }
      registry
    end

    def registry
      Registry.instance
    end

    def query(question)
      load_system unless registry.loaded?
      QueryEngine.new(registry).query(question)
    end

    def blast_radius(name)
      load_system unless registry.loaded?
      Graph.new(registry).blast_radius(name)
    end

    def graph
      load_system unless registry.loaded?
      Graph.new(registry)
    end

    def ask(question)
      load_system unless registry.loaded?
      AnswerEngine.new(registry).answer(question)
    end

    def all
      registry.all
    end
  end
end
