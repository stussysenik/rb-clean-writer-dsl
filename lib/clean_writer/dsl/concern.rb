# frozen_string_literal: true

module CleanWriter
  module DSL
    class Concern
      attr_reader :name, :capabilities

      def initialize(name, &block)
        @name = name
        @capabilities = {}
        instance_eval(&block) if block
        Registry.instance.register(:concern, name, self)
      end

      def searchable_text
        "#{name} #{@capabilities.keys.join(' ')} #{@capabilities.values.join(' ')}"
      end

      def method_missing(method_name, *args)
        @capabilities[method_name] = args.length == 1 ? args.first : args
      end

      def respond_to_missing?(*)
        true
      end
    end

    module ConcernDSL
      def concern(name, &block)
        Concern.new(name, &block)
      end
    end
  end
end
