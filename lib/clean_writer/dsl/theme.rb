# frozen_string_literal: true

module CleanWriter
  module DSL
    class Theme < Base
      class << self
        attr_reader :_colors, :_typography_config, :_spacing_config, :_effects_config, :_presets

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_colors, {})
          subclass.instance_variable_set(:@_typography_config, {})
          subclass.instance_variable_set(:@_spacing_config, {})
          subclass.instance_variable_set(:@_effects_config, {})
          subclass.instance_variable_set(:@_presets, {})
        end

        def colors(&block)
          cap = BlockCapture.new(:colors)
          cap.instance_eval(&block)
          @_colors = cap.to_h
        end

        def typography(&block)
          cap = BlockCapture.new(:typography)
          cap.instance_eval(&block)
          @_typography_config = cap.to_h
        end

        def spacing(&block)
          cap = BlockCapture.new(:spacing)
          cap.instance_eval(&block)
          @_spacing_config = cap.to_h
        end

        def effects(&block)
          cap = BlockCapture.new(:effects)
          cap.instance_eval(&block)
          @_effects_config = cap.to_h
        end

        def preset(name, opts = {})
          @_presets[name] = opts
        end

        def searchable_text
          super + " " + @_presets.keys.join(" ") + " " +
            @_colors.keys.join(" ") + " colors typography spacing"
        end

        def register!
          register_as(:theme)
        end
      end
    end
  end
end
