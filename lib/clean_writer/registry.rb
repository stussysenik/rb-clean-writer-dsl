# frozen_string_literal: true

require "singleton"

module CleanWriter
  class Registry
    include Singleton

    attr_reader :systems, :components, :services, :stores, :modes, :themes,
                :motions, :layouts, :concerns

    def initialize
      clear!
    end

    def clear!
      @systems    = {}
      @components = {}
      @services   = {}
      @stores     = {}
      @modes      = {}
      @themes     = {}
      @motions    = {}
      @layouts    = {}
      @concerns   = {}
      @loaded     = false
    end

    def register(type, name, definition)
      collection = send(:"#{type}s")
      collection[name] = definition
      @loaded = true
    end

    def loaded?
      @loaded
    end

    def find(name)
      all_flat.find { |_k, v| v.name == name || v.class.name&.split("::")&.last == name.to_s }&.last
    end

    def find_by_keyword(keyword)
      keyword = keyword.to_s.downcase
      all_flat.select do |_k, v|
        v.searchable_text.downcase.include?(keyword)
      end.map(&:last)
    end

    def all
      {
        systems: @systems,
        components: @components,
        services: @services,
        stores: @stores,
        modes: @modes,
        themes: @themes,
        motions: @motions,
        layouts: @layouts,
        concerns: @concerns
      }
    end

    def all_flat
      all.values.reduce({}, :merge)
    end

    def stats
      all.transform_values(&:size)
    end
  end
end
