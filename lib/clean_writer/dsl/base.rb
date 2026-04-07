# frozen_string_literal: true

module CleanWriter
  module DSL
    class Base
      class << self
        attr_reader :_name, :_purpose, :_file, :_route, :_notes,
                    :_dependencies, :_touches, :_ui_behavior_block,
                    :_constraints, :_metadata

        def inherited(subclass)
          super
          subclass.instance_variable_set(:@_dependencies, [])
          subclass.instance_variable_set(:@_touches, [])
          subclass.instance_variable_set(:@_constraints, [])
          subclass.instance_variable_set(:@_notes, [])
          subclass.instance_variable_set(:@_metadata, {})
        end

        # ── Identity ──────────────────────────────────────

        def name(value = nil)
          return @_name || self.to_s.split("::").last.to_sym if value.nil?
          @_name = value.to_sym
        end

        def purpose(value)
          @_purpose = value
        end

        def file(value)
          @_file = value
        end

        def route(value)
          @_route = value
        end

        # ── Relationships ─────────────────────────────────

        def depends_on(target, opts = {})
          @_dependencies << { target: target }.merge(opts)
        end

        def touches(target, opts = {})
          @_touches << { target: target }.merge(opts)
        end

        # ── Constraints ───────────────────────────────────

        def constraint(name, &block)
          c = Constraint.new(name)
          c.instance_eval(&block) if block
          @_constraints << c
        end

        # ── UI Behavior ───────────────────────────────────

        def ui_behavior(&block)
          @_ui_behavior_block = UIBehavior.build(&block)
        end

        # ── Metadata (catch-all for DSL keywords) ─────────

        def note(text)
          @_notes << text
        end

        def method_missing(method_name, *args, &block)
          if block
            @_metadata[method_name] = BlockCapture.new(method_name).tap { |bc| bc.instance_eval(&block) }
          elsif args.length == 1 && args.first.is_a?(Hash)
            @_metadata[method_name] = args.first
          elsif args.length == 1
            @_metadata[method_name] = args.first
          else
            @_metadata[method_name] = args
          end
        end

        def respond_to_missing?(*)
          true
        end

        # ── Search ────────────────────────────────────────

        def searchable_text
          parts = [name.to_s, _purpose.to_s]
          parts += _notes
          parts += _dependencies.map { |d| d[:target].to_s }
          parts += _touches.map { |t| t[:target].to_s }
          parts += _constraints.map(&:name).map(&:to_s)
          parts += _metadata.keys.map(&:to_s)
          parts += _metadata.values.map(&:to_s)
          parts.join(" ")
        end

        # ── Registration ──────────────────────────────────

        def register_as(type)
          Registry.instance.register(type, name, self)
        end
      end
    end

    # ── Constraint ──────────────────────────────────────

    class Constraint
      instance_methods.each do |m|
        undef_method(m) unless m =~ /^(__|\b(object_id|class|instance_eval|instance_variable_get|instance_variable_set|respond_to\?|send|method_missing|respond_to_missing\?|is_a\?|kind_of\?|nil\?|freeze|frozen\?|tap|inspect|to_s|equal\?|hash|__send__|__id__)\b)/
      end

      attr_reader :name, :rules

      def initialize(name)
        @name = name
        @rules = {}
      end

      def method_missing(method_name, *args)
        @rules[method_name] = args.length == 1 ? args.first : args
      end

      def respond_to_missing?(*)
        true
      end
    end

    # ── BlockCapture ────────────────────────────────────
    # Captures arbitrary nested DSL blocks as data

    class BlockCapture < BasicObject
      def _name
        @_name
      end

      def _data
        @_data
      end

      def initialize(name)
        @_name = name
        @_data = {}
      end

      def method_missing(method_name, *args, &block)
        if block
          sub = BlockCapture.new(method_name)
          sub.instance_eval(&block)
          @_data[method_name] = sub
        elsif args.length == 1
          @_data[method_name] = args.first
        else
          @_data[method_name] = args
        end
      end

      def respond_to_missing?(*)
        true
      end

      def to_s
        @_data.map { |k, v| "#{k}: #{v}" }.join(", ")
      end

      def to_h
        @_data.each_with_object({}) do |(k, v), h|
          h[k] = v.is_a?(BlockCapture) ? v.to_h : v
        end
      end

      def is_a?(klass)
        klass == BlockCapture || super
      end

      def class
        BlockCapture
      end

      def inspect
        "#<BlockCapture #{@_name}: #{@_data.keys.join(', ')}>"
      end
    end
  end
end
