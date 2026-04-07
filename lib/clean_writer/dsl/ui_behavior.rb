# frozen_string_literal: true

module CleanWriter
  module DSL
    class UIBehavior
      attr_reader :rules

      def initialize
        @rules = {}
      end

      def self.build(&block)
        ub = new
        ub.instance_eval(&block)
        ub
      end

      def overflow(type, opts = {})
        @rules[:overflow] = { type: type }.merge(opts)
      end

      def content_count(target, opts = {})
        @rules[:content_count] ||= []
        @rules[:content_count] << { target: target }.merge(opts)
      end

      def empty_state(message)
        @rules[:empty_state] = message
      end

      def input(type)
        @rules[:input] = type
      end

      def cursor(position, opts = {})
        @rules[:cursor] = { position: position }.merge(opts)
      end

      def selection(type)
        @rules[:selection] = type
      end

      def truncation(type, opts = {})
        @rules[:truncation] = { type: type }.merge(opts)
      end

      def interaction(*types)
        @rules[:interaction] = types
      end

      def touch_target(size, opts = {})
        @rules[:touch_target] = { size: size }.merge(opts)
      end

      def gesture(name, opts = {})
        @rules[:gesture] ||= []
        @rules[:gesture] << { name: name }.merge(opts)
      end

      def accessibility(key, opts = {})
        @rules[:accessibility] ||= {}
        @rules[:accessibility][key] = opts
      end

      def rendering(type, opts = {})
        @rules[:rendering] = { type: type }.merge(opts)
      end

      def z_index(value, opts = {})
        @rules[:z_index] = { value: value }.merge(opts)
      end

      def typography(type, opts = {})
        @rules[:typography] = { type: type }.merge(opts)
      end

      def font(family, opts = {})
        @rules[:font] = { family: family }.merge(opts)
      end

      def annotation(position, opts = {})
        @rules[:annotation] = { position: position }.merge(opts)
      end

      def method_missing(method_name, *args)
        if args.length == 1 && args.first.is_a?(Hash)
          @rules[method_name] = args.first
        elsif args.length == 1
          @rules[method_name] = args.first
        else
          @rules[method_name] = args
        end
      end

      def respond_to_missing?(*)
        true
      end

      def to_s
        @rules.map { |k, v| "  #{k}: #{v}" }.join("\n")
      end
    end
  end
end
