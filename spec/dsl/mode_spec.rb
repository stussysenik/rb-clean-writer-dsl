# frozen_string_literal: true

RSpec.describe "Writing Modes" do
  before(:each) { CleanWriter.load_system }

  describe TypewriterMode do
    it "is registered as a mode" do
      expect(CleanWriter.registry.modes[:typewriter]).to eq(described_class)
    end

    it "has the no_backspace constraint" do
      constraint_names = described_class._constraints.map(&:name)
      expect(constraint_names).to include(:no_backspace)
    end

    it "has the no_selection constraint" do
      constraint_names = described_class._constraints.map(&:name)
      expect(constraint_names).to include(:no_selection)
    end

    it "depends on text_stats_service and syntax_worker" do
      dep_targets = described_class._dependencies.map { |d| d[:target] }
      expect(dep_targets).to include(:text_stats_service, :syntax_worker)
    end

    it "has ui_behavior with append_only input" do
      ub = described_class._ui_behavior_block
      expect(ub.rules[:input]).to eq(:append_only)
    end

    it "touches toolbar and syntax_panel" do
      touch_targets = described_class._touches.map { |t| t[:target] }
      expect(touch_targets).to include(:toolbar, :syntax_panel)
    end
  end

  describe SongMode do
    it "is registered as a mode" do
      expect(CleanWriter.registry.modes[:song]).to eq(described_class)
    end

    it "depends on song_analysis_service" do
      dep_targets = described_class._dependencies.map { |d| d[:target] }
      expect(dep_targets).to include(:song_analysis_service)
    end

    it "depends on cmu_dictionary" do
      dep_targets = described_class._dependencies.map { |d| d[:target] }
      expect(dep_targets).to include(:cmu_dictionary)
    end

    it "has syllable_counting and rhyme_detection features" do
      expect(described_class._features.keys).to include(:syllable_counting, :rhyme_detection)
    end
  end

  describe MarkdownMode do
    it "supports headings, code_blocks, checklists, strikethrough, preview" do
      expect(described_class._features.keys).to include(:headings, :code_blocks, :checklists, :strikethrough, :preview)
    end
  end

  describe CodeMode do
    it "has syntax_highlighting feature" do
      expect(described_class._features.keys).to include(:syntax_highlighting)
    end

    it "has standard input (backspace allowed)" do
      ub = described_class._ui_behavior_block
      expect(ub.rules[:input]).to eq(:standard)
    end
  end
end
