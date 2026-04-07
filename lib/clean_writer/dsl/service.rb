# frozen_string_literal: true

module CleanWriter
  module DSL
    class Service < Base
      class << self
        attr_reader :_inputs, :_outputs, :_runs_in

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_inputs, [])
          subclass.instance_variable_set(:@_outputs, [])
          subclass.instance_variable_set(:@_runs_in, :main_thread)
        end

        def input(name, opts = {})
          @_inputs << { name: name }.merge(opts)
        end

        def output(name, opts = {})
          @_outputs << { name: name }.merge(opts)
        end

        def runs_in(context)
          @_runs_in = context
        end

        def processes(what, opts = {})
          @_metadata[:processes] = { what: what }.merge(opts)
        end

        def uses(library, opts = {})
          @_metadata[:uses] ||= []
          @_metadata[:uses] << { library: library }.merge(opts)
        end

        def register!
          register_as(:service)
        end
      end
    end
  end
end
