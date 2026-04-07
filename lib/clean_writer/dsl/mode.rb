# frozen_string_literal: true

module CleanWriter
  module DSL
    class Mode < Base
      class << self
        attr_reader :_mode_type, :_features, :_keyboard_shortcuts

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_mode_type, nil)
          subclass.instance_variable_set(:@_features, {})
          subclass.instance_variable_set(:@_keyboard_shortcuts, {})
        end

        def mode_type(value)
          @_mode_type = value
        end

        def feature(name, opts = {}, &block)
          if block
            cap = BlockCapture.new(name)
            cap.instance_eval(&block)
            @_features[name] = cap
          else
            @_features[name] = opts
          end
        end

        def keyboard_shortcut(key, opts = {})
          @_keyboard_shortcuts[key] = opts
        end

        def supports(*capabilities)
          @_metadata[:supports] = capabilities.flatten
        end

        def searchable_text
          super + " " + @_mode_type.to_s + " " + @_features.keys.join(" ")
        end

        def register!
          register_as(:mode)
        end
      end
    end
  end
end
