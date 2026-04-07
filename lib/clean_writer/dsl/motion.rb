# frozen_string_literal: true

module CleanWriter
  module DSL
    class Motion < Base
      class << self
        attr_reader :_timings, :_easings, :_animations, :_kill_switches

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_timings, {})
          subclass.instance_variable_set(:@_easings, {})
          subclass.instance_variable_set(:@_animations, {})
          subclass.instance_variable_set(:@_kill_switches, [])
        end

        def timing(name, value)
          @_timings[name] = value
        end

        def easing(name, value)
          @_easings[name] = value
        end

        def animation(name, opts = {}, &block)
          if block
            cap = BlockCapture.new(name)
            cap.instance_eval(&block)
            @_animations[name] = cap
          else
            @_animations[name] = opts
          end
        end

        def kill_switch(description)
          @_kill_switches << description
        end

        def disables_when(&block)
          cap = BlockCapture.new(:disables_when)
          cap.instance_eval(&block)
          @_metadata[:disables_when] = cap
        end

        def searchable_text
          super + " motion animation transition " +
            @_timings.keys.join(" ") + " " + @_animations.keys.join(" ")
        end

        def register!
          register_as(:motion)
        end
      end
    end
  end
end
