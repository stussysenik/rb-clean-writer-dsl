# frozen_string_literal: true

module CleanWriter
  module DSL
    class Layout < Base
      class << self
        attr_reader :_breakpoints, :_container_config, :_pwa_config

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_breakpoints, {})
          subclass.instance_variable_set(:@_container_config, {})
          subclass.instance_variable_set(:@_pwa_config, {})
        end

        def breakpoint(name, opts = {})
          @_breakpoints[name] = opts
        end

        def container(opts = {})
          @_container_config = opts
        end

        def pwa(&block)
          cap = BlockCapture.new(:pwa)
          cap.instance_eval(&block)
          @_pwa_config = cap.to_h
        end

        def searchable_text
          super + " layout responsive breakpoint " +
            @_breakpoints.keys.join(" ") + " pwa"
        end

        def register!
          register_as(:layout)
        end
      end
    end
  end
end
