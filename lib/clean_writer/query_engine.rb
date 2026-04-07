# frozen_string_literal: true

module CleanWriter
  class QueryEngine
    STOP_WORDS = %w[what how does is the a an of for in to when where which who why
                    do did will would should can could cant cannot work works working
                    handle handles handled manage manages managed
                    use uses used get gets got make makes made
                    have has had if it its this that these those
                    about with from just also still then than
                    happen happens happened you your i my me we our
                    be been being am are was were
                    not no dont doesnt isnt arent wont].freeze

    def initialize(registry)
      @registry = registry
    end

    def query(question)
      keywords = extract_keywords(question)
      results = score_all(keywords)
      results.sort_by { |r| -r[:score] }.first(10)
    end

    private

    def extract_keywords(question)
      question
        .downcase
        .gsub(/[?.,!'"()]/, "")
        .split(/\s+/)
        .reject { |w| STOP_WORDS.include?(w) || w.length < 2 }
    end

    def score_all(keywords)
      @registry.all_flat.map do |key, definition|
        text = definition.searchable_text.downcase
        score = keywords.sum do |kw|
          next 0 unless text.include?(kw)

          points = 0

          # Exact match in name gets highest score
          if definition.name.to_s.downcase.include?(kw)
            points += 10
          end

          # Match in purpose
          if definition.respond_to?(:_purpose) && definition._purpose.to_s.downcase.include?(kw)
            points += 5
          end

          # Match in semantics
          if definition.respond_to?(:_semantics) && definition._semantics.to_s.downcase.include?(kw)
            points += 5
          end

          # Match in feature names
          if definition.respond_to?(:_features) && definition._features.is_a?(Hash) && definition._features.keys.any? { |f| f.to_s.include?(kw) }
            points += 8
          end

          # Match in notes
          if definition.respond_to?(:_notes) && definition._notes.any? { |n| n.downcase.include?(kw) }
            points += 3
          end

          # Fallback: it's somewhere in the searchable text
          points += 1 if points == 0

          points
        end

        next nil if score == 0

        {
          name: definition.name,
          type: type_for(definition),
          score: score,
          purpose: definition.respond_to?(:_purpose) ? definition._purpose : nil,
          file: definition.respond_to?(:_file) ? definition._file : nil
        }
      end.compact
    end

    def type_for(definition)
      case definition
      when Class
        if definition < DSL::Mode then :mode
        elsif definition < DSL::Component then :component
        elsif definition < DSL::Service then :service
        elsif definition < DSL::Store then :store
        elsif definition < DSL::Theme then :theme
        elsif definition < DSL::Motion then :motion
        elsif definition < DSL::Layout then :layout
        elsif definition < DSL::System then :system
        else :unknown
        end
      when DSL::Concern then :concern
      else :unknown
      end
    end
  end
end
