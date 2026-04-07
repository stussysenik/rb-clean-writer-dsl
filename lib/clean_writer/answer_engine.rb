# frozen_string_literal: true

module CleanWriter
  class AnswerEngine
    # Question classification patterns
    WHAT_HAPPENS = /what happens|what occurs|what does .+ do|what if|when .+ happens/i
    HOW_DOES     = /how does|how do|how is|how are|how should|how would|how to/i
    WHERE_IS     = /where is|where does|where do|where are|which file|which component|what file/i
    WHAT_BREAKS  = /what breaks|what is affected|blast radius|impact|side effect|ripple/i
    WHAT_USES    = /what uses|who uses|what depends|who depends|what needs|who needs/i
    WHAT_IS      = /what is|what are|describe|explain|tell me about|define/i
    CAN_I        = /\bcan i\b|is it possible|does it support|\bcan you\b/i
    WHY          = /why\b|reason for/i

    def initialize(registry)
      @registry = registry
      @query = QueryEngine.new(registry)
      @graph = Graph.new(registry)
    end

    def answer(question)
      question = question.strip
      type = classify(question)
      keywords = extract_subjects(question)
      matches = @query.query(question)

      case type
      when :what_happens
        answer_what_happens(question, keywords, matches)
      when :how_does
        answer_how_does(question, keywords, matches)
      when :where_is
        answer_where_is(question, keywords, matches)
      when :what_breaks
        answer_what_breaks(question, keywords, matches)
      when :what_uses
        answer_what_uses(question, keywords, matches)
      when :can_i
        answer_can_i(question, keywords, matches)
      when :why
        answer_why(question, keywords, matches)
      else
        answer_what_is(question, keywords, matches)
      end
    end

    private

    def classify(question)
      case question
      when WHAT_HAPPENS then :what_happens
      when HOW_DOES     then :how_does
      when WHERE_IS     then :where_is
      when WHAT_BREAKS  then :what_breaks
      when WHAT_USES    then :what_uses
      when WHY          then :why
      when CAN_I        then :can_i
      else :what_is
      end
    end

    def extract_subjects(question)
      question
        .downcase
        .gsub(/[?.,!'"()]/, "")
        .split(/\s+/)
        .reject { |w| QueryEngine::STOP_WORDS.include?(w) || w.length < 2 }
    end

    # ── Answer Generators ─────────────────────────────────

    def answer_what_happens(question, keywords, matches)
      return no_match(question) if matches.empty?

      lines = ["## What happens: #{keywords.join(' ')}"]
      lines << ""

      # Find the primary subject
      primary = resolve_definition(matches.first[:name])
      return no_match(question) unless primary

      # Trace the behavior chain
      lines += trace_behavior(primary)
      lines += trace_constraints(primary)
      lines += trace_touches_chain(primary)
      lines += trace_ui_behavior(primary)
      lines += collect_notes(primary)

      { type: :what_happens, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_how_does(question, keywords, matches)
      return no_match(question) if matches.empty?

      lines = ["## How it works: #{keywords.join(' ')}"]
      lines << ""

      primary = resolve_definition(matches.first[:name])
      return no_match(question) unless primary

      # Dependencies = the "how" — what does it use to accomplish this?
      lines += trace_dependencies(primary)
      lines += trace_features(primary)
      lines += trace_ui_behavior(primary)
      lines += collect_notes(primary)

      { type: :how_does, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_where_is(question, keywords, matches)
      return no_match(question) if matches.empty?

      lines = ["## Location: #{keywords.join(' ')}"]
      lines << ""

      matches.first(5).each do |m|
        defn = resolve_definition(m[:name])
        next unless defn
        file = defn.respond_to?(:_file) ? defn._file : nil
        lines << "**#{m[:name]}** (#{m[:type]})"
        lines << "  file: `#{file}`" if file
        lines << "  purpose: #{defn._purpose}" if defn.respond_to?(:_purpose) && defn._purpose
        lines << ""
      end

      { type: :where_is, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_what_breaks(question, keywords, matches)
      return no_match(question) if matches.empty?

      target_name = matches.first[:name]
      result = @graph.blast_radius(target_name)

      lines = ["## Blast radius: #{target_name}"]
      lines << ""

      if result[:error]
        lines << "Could not find: #{target_name}"
      else
        lines << "If you touch **#{result[:target]}** (#{result[:type]}):"
        lines << ""

        if result[:directly_affected].any?
          lines << "**Directly affected:**"
          result[:directly_affected].each do |dep|
            defn = resolve_definition(dep[:name])
            purpose = defn && defn.respond_to?(:_purpose) ? " — #{defn._purpose}" : ""
            lines << "  #{dep[:relationship]} -> **#{dep[:name]}** (#{dep[:type]})#{purpose}"
          end
          lines << ""
        end

        lines << "**Total blast radius:** #{result[:total_blast_radius]} definitions"
      end

      { type: :what_breaks, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_what_uses(question, keywords, matches)
      return no_match(question) if matches.empty?

      target_name = matches.first[:name]
      lines = ["## What depends on: #{target_name}"]
      lines << ""

      # Find everything that depends_on or touches this
      dependents = find_all_dependents(target_name)
      if dependents.any?
        dependents.each do |dep|
          lines << "- **#{dep[:name]}** (#{dep[:type]}) — #{dep[:relationship]}"
        end
      else
        lines << "Nothing directly depends on #{target_name}"
      end

      lines << ""

      # Also show what this thing depends on
      primary = resolve_definition(target_name)
      if primary && primary.respond_to?(:_dependencies) && primary._dependencies.any?
        lines << "**#{target_name} itself depends on:**"
        primary._dependencies.each do |dep|
          reason = dep[:for] ? " (for: #{dep[:for]})" : ""
          lines << "- #{dep[:target]}#{reason}"
        end
      end

      { type: :what_uses, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_can_i(question, keywords, matches)
      return no_match(question) if matches.empty?

      lines = ["## Capability check: #{keywords.join(' ')}"]
      lines << ""

      primary = resolve_definition(matches.first[:name])
      return no_match(question) unless primary

      # Check features
      if primary.respond_to?(:_features) && primary._features.any?
        lines << "**Supported features:**"
        primary._features.each do |name, _|
          lines << "  - #{name}"
        end
        lines << ""
      end

      # Check supports metadata
      if primary.respond_to?(:_metadata) && primary._metadata[:supports]
        lines << "**Also supports:** #{primary._metadata[:supports].join(', ')}"
        lines << ""
      end

      # Check constraints (things you CAN'T do)
      if primary.respond_to?(:_constraints) && primary._constraints.any?
        lines << "**Constraints (things restricted):**"
        primary._constraints.each do |c|
          reason = c.rules[:reason] || ""
          lines << "  - #{c.name}: #{reason}"
        end
        lines << ""
      end

      lines += collect_notes(primary)

      { type: :can_i, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_why(question, keywords, matches)
      return no_match(question) if matches.empty?

      lines = ["## Why: #{keywords.join(' ')}"]
      lines << ""

      primary = resolve_definition(matches.first[:name])
      return no_match(question) unless primary

      # Purpose is the "why"
      if primary.respond_to?(:_purpose) && primary._purpose
        lines << "**Purpose:** #{primary._purpose}"
        lines << ""
      end

      # Notes often contain the reasoning
      lines += collect_notes(primary)

      # Constraints contain reasons
      if primary.respond_to?(:_constraints) && primary._constraints.any?
        lines << "**Design constraints:**"
        primary._constraints.each do |c|
          reason = c.rules[:reason] || "no reason documented"
          lines << "  - #{c.name}: #{reason}"
        end
        lines << ""
      end

      { type: :why, answer: lines.join("\n"), sources: matches.first(5) }
    end

    def answer_what_is(question, keywords, matches)
      return no_match(question) if matches.empty?

      lines = ["## #{matches.first[:name]} (#{matches.first[:type]})"]
      lines << ""

      primary = resolve_definition(matches.first[:name])
      return no_match(question) unless primary

      if primary.respond_to?(:_purpose) && primary._purpose
        lines << "**Purpose:** #{primary._purpose}"
        lines << ""
      end

      if primary.respond_to?(:_file) && primary._file
        lines << "**File:** `#{primary._file}`"
        lines << ""
      end

      lines += trace_dependencies(primary)
      lines += trace_features(primary)
      lines += trace_ui_behavior(primary)
      lines += trace_touches_chain(primary)
      lines += collect_notes(primary)

      { type: :what_is, answer: lines.join("\n"), sources: matches.first(5) }
    end

    # ── Trace Helpers ─────────────────────────────────────

    def trace_behavior(defn)
      lines = []

      # Mode-specific behavior
      if defn.respond_to?(:_mode_type) && defn._mode_type
        lines << "**Mode:** #{defn._mode_type}"
        lines << ""
      end

      # Features describe what happens
      if defn.respond_to?(:_features) && defn._features.any?
        lines << "**Active behaviors:**"
        defn._features.each do |name, feat|
          if feat.is_a?(CleanWriter::DSL::BlockCapture)
            lines << "  - **#{name}**: #{feat._data.map { |k,v| "#{k}=#{v}" }.join(', ')}"
          else
            lines << "  - **#{name}**: #{feat.inspect}"
          end
        end
        lines << ""
      end

      lines
    end

    def trace_constraints(defn)
      lines = []
      return lines unless defn.respond_to?(:_constraints) && defn._constraints.any?

      lines << "**Constraints (rules enforced):**"
      defn._constraints.each do |c|
        disabled = c.rules[:disables]
        reason = c.rules[:reason]
        lines << "  - **#{c.name}**"
        lines << "    disables: #{disabled.inspect}" if disabled
        lines << "    reason: #{reason}" if reason
      end
      lines << ""
      lines
    end

    def trace_dependencies(defn)
      lines = []
      return lines unless defn.respond_to?(:_dependencies) && defn._dependencies.any?

      lines << "**Depends on:**"
      defn._dependencies.each do |dep|
        reason = dep[:for] ? " — for #{dep[:for]}" : ""
        lines << "  - **#{dep[:target]}**#{reason}"
      end
      lines << ""
      lines
    end

    def trace_features(defn)
      lines = []
      return lines unless defn.respond_to?(:_features) && defn._features.any?

      lines << "**Features:**"
      defn._features.each do |name, feat|
        if feat.is_a?(CleanWriter::DSL::BlockCapture)
          details = feat._data.map { |k, v|
            val = v.is_a?(CleanWriter::DSL::BlockCapture) ? v._data.inspect : v.inspect
            "#{k}: #{val}"
          }.join(", ")
          lines << "  - **#{name}** — #{details}"
        elsif feat.is_a?(Hash) && feat.any?
          lines << "  - **#{name}** — #{feat.map { |k,v| "#{k}: #{v}" }.join(', ')}"
        else
          lines << "  - **#{name}**"
        end
      end
      lines << ""
      lines
    end

    def trace_touches_chain(defn)
      lines = []
      return lines unless defn.respond_to?(:_touches) && defn._touches.any?

      lines << "**Downstream effects (touches):**"
      defn._touches.each do |t|
        updates = t[:updates]
        update_str = updates ? " -> updates #{Array(updates).join(', ')}" : ""
        lines << "  - **#{t[:target]}**#{update_str}"

        # Follow one level deeper
        target_defn = resolve_definition(t[:target])
        if target_defn && target_defn.respond_to?(:_touches) && target_defn._touches.any?
          target_defn._touches.each do |t2|
            updates2 = t2[:updates]
            u2 = updates2 ? " -> #{Array(updates2).join(', ')}" : ""
            lines << "      -> **#{t2[:target]}**#{u2}"
          end
        end
      end
      lines << ""
      lines
    end

    def trace_ui_behavior(defn)
      lines = []
      ub = defn.respond_to?(:_ui_behavior_block) ? defn._ui_behavior_block : nil
      return lines unless ub && ub.rules.any?

      lines << "**UI behavior:**"
      ub.rules.each do |key, value|
        case value
        when Hash
          lines << "  - #{key}: #{value.map { |k,v| "#{k}=#{v}" }.join(', ')}"
        when Array
          value.each do |item|
            if item.is_a?(Hash)
              lines << "  - #{key}: #{item.map { |k,v| "#{k}=#{v}" }.join(', ')}"
            else
              lines << "  - #{key}: #{item}"
            end
          end
        else
          lines << "  - #{key}: #{value}"
        end
      end
      lines << ""
      lines
    end

    def collect_notes(defn)
      lines = []
      return lines unless defn.respond_to?(:_notes) && defn._notes.any?

      lines << "**Notes:**"
      defn._notes.each { |n| lines << "  > #{n}" }
      lines << ""
      lines
    end

    def resolve_definition(name)
      @registry.find(name)
    end

    def find_all_dependents(target_name)
      @registry.all_flat.map do |_key, definition|
        next unless definition.respond_to?(:_dependencies) && definition._dependencies
        next unless definition.respond_to?(:_touches) && definition._touches

        is_dep = definition._dependencies.any? { |d| d[:target] == target_name }
        is_touch = definition._touches.any? { |t| t[:target] == target_name }

        if is_dep
          { name: definition.name, type: type_label(definition), relationship: :depends_on }
        elsif is_touch
          { name: definition.name, type: type_label(definition), relationship: :touches }
        end
      end.compact
    end

    def type_label(definition)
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

    def no_match(question)
      {
        type: :no_match,
        answer: "I couldn't find anything in the system matching: \"#{question}\"\n\nTry rephrasing or using keywords from the DSL (e.g., typewriter, rhyme, theme, syntax, animation).",
        sources: []
      }
    end
  end
end
