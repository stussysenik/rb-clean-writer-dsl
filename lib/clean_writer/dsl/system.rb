# frozen_string_literal: true

module CleanWriter
  module DSL
    class System < Base
      class << self
        attr_reader :_modes, :_integrations

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_modes, [])
          subclass.instance_variable_set(:@_integrations, {})
        end

        def has_mode(mode_sym)
          @_modes << mode_sym
        end

        def integrates_with(service, opts = {})
          @_integrations[service] = opts
        end

        def deploys_to(target, opts = {})
          @_metadata[:deploys_to] = { target: target }.merge(opts)
        end

        def builds_with(tool, opts = {})
          @_metadata[:builds_with] = { tool: tool }.merge(opts)
        end

        def tests_with(tool, opts = {})
          @_metadata[:tests_with] = { tool: tool }.merge(opts)
        end

        def register!
          # Deduplicate modes accumulated from repeated load calls
          @_modes = @_modes.uniq if @_modes
          register_as(:system)
        end
      end
    end
  end
end
