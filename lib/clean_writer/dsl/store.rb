# frozen_string_literal: true

module CleanWriter
  module DSL
    class Store < Base
      class << self
        attr_reader :_fields, :_backend, :_singleton, :_indexes, :_semantics

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_fields, {})
          subclass.instance_variable_set(:@_backend, :local_storage)
          subclass.instance_variable_set(:@_singleton, false)
          subclass.instance_variable_set(:@_indexes, [])
          subclass.instance_variable_set(:@_semantics, nil)
        end

        def backend(type)
          @_backend = type
        end

        def singleton(value = true)
          @_singleton = value
        end

        def fields(groups = {})
          @_fields.merge!(groups)
        end

        def index(*names)
          @_indexes += names
        end

        def semantics(text)
          @_semantics = text
        end

        def syncs_with(target, opts = {})
          @_metadata[:syncs_with] = { target: target }.merge(opts)
        end

        def feeds_into(*targets)
          @_metadata[:feeds_into] = targets
        end

        def searchable_text
          super + " " + @_semantics.to_s + " " + @_fields.values.flatten.join(" ")
        end

        def register!
          register_as(:store)
        end
      end
    end
  end
end
