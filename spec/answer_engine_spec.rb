# frozen_string_literal: true

RSpec.describe CleanWriter::AnswerEngine do
  before(:each) { CleanWriter.load_system }

  let(:engine) { described_class.new(CleanWriter.registry) }

  describe "question classification" do
    it "classifies 'what happens' questions" do
      result = engine.answer("what happens when you type?")
      expect(result[:type]).to eq(:what_happens)
    end

    it "classifies 'how does' questions" do
      result = engine.answer("how does rhyme detection work?")
      expect(result[:type]).to eq(:how_does)
    end

    it "classifies 'where is' questions" do
      result = engine.answer("where is the theme customizer?")
      expect(result[:type]).to eq(:where_is)
    end

    it "classifies 'what breaks' questions" do
      result = engine.answer("what breaks if I change the syntax worker?")
      expect(result[:type]).to eq(:what_breaks)
    end

    it "classifies 'what uses' questions" do
      result = engine.answer("what uses the CMU dictionary?")
      expect(result[:type]).to eq(:what_uses)
    end

    it "classifies 'why' questions" do
      result = engine.answer("why can't you use backspace?")
      expect(result[:type]).to eq(:why)
    end

    it "classifies 'can I' questions" do
      result = engine.answer("can I delete preset themes?")
      expect(result[:type]).to eq(:can_i)
    end

    it "defaults to 'what_is' for unclassified questions" do
      result = engine.answer("tell me about the toolbar")
      expect(result[:type]).to eq(:what_is)
    end
  end

  describe "behavioral answers" do
    it "explains typewriter mode constraints" do
      result = engine.answer("what happens when you type in typewriter mode?")
      expect(result[:answer]).to include("no_backspace")
      expect(result[:answer]).to include("append_only")
    end

    it "traces rhyme detection dependencies" do
      result = engine.answer("how does rhyme detection work?")
      expect(result[:answer]).to include("cmu_dictionary")
      expect(result[:answer]).to include("rhyme_detection")
    end

    it "shows blast radius for syntax_worker" do
      result = engine.answer("what breaks if I change the syntax worker?")
      expect(result[:answer]).to include("syntax_worker")
      expect(result[:answer]).to include("typewriter")
      expect(result[:answer]).to include("Directly affected")
    end

    it "explains why backspace is disabled" do
      result = engine.answer("why can't you use backspace in typewriter mode?")
      expect(result[:answer]).to include("forward")
      expect(result[:answer]).to include("no_backspace")
    end

    it "locates files for components" do
      result = engine.answer("where is the theme customizer?")
      expect(result[:answer]).to include("src/components/ThemeCustomizer/")
    end

    it "answers capability questions from notes" do
      result = engine.answer("can I delete preset themes?")
      answer = result[:answer]
      expect(answer.include?("preset") || answer.include?("theme")).to be true
    end

    it "describes components fully" do
      result = engine.answer("what is the harmonica gesture?")
      expect(result[:answer]).to include("3-stage drag")
      expect(result[:answer]).to include("gsap")
    end

    it "handles CJK questions" do
      result = engine.answer("how does the app handle CJK input?")
      answer = result[:answer]
      expect(answer.include?("Intl.Segmenter") || answer.include?("CJK") || answer.include?("cjk")).to be true
    end
  end

  describe "edge cases" do
    it "returns no_match for nonsense" do
      result = engine.answer("xyzzy frobnicator quantum")
      expect(result[:type]).to eq(:no_match)
      expect(result[:answer]).to include("couldn't find")
    end

    it "always returns a hash with :type, :answer, :sources" do
      result = engine.answer("how does syntax highlighting work?")
      expect(result).to include(:type, :answer, :sources)
    end

    it "sources are arrays" do
      result = engine.answer("what is the toolbar?")
      expect(result[:sources]).to be_an(Array)
    end
  end
end
