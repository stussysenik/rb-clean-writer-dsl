# frozen_string_literal: true

module CleanWriter
  module DSL
    class Component < Base
      class << self
        attr_reader :_children, :_props, :_emits

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_children, [])
          subclass.instance_variable_set(:@_props, {})
          subclass.instance_variable_set(:@_emits, [])
        end

        def has_child(name, opts = {})
          @_children << { name: name }.merge(opts)
        end

        def prop(name, opts = {})
          @_props[name] = opts
        end

        def emits(event, opts = {})
          @_emits << { event: event }.merge(opts)
        end

        def renders_with(*components)
          @_metadata[:renders_with] = components.flatten
        end

        def embeddable(value = true)
          @_metadata[:embeddable] = value
        end

        def register!
          register_as(:component)
        end
      end
    end
  end
end
