# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Services" do
  let(:registry) { CleanWriter::Registry.instance }

  describe "SyntaxWorker" do
    let(:service) { registry.services[:syntax_worker] }

    it "is registered as a service" do
      expect(service).not_to be_nil
      expect(service.name).to eq(:syntax_worker)
    end

    it "runs in a web worker" do
      expect(service._runs_in).to eq(:web_worker)
    end

    it "uses Compromise.js" do
      uses = service._metadata[:uses]
      expect(uses).to be_an(Array)
      expect(uses.first[:library]).to eq(:compromise)
    end

    it "has NLP-related features in searchable text" do
      text = service.searchable_text
      expect(text).to include("NLP")
    end

    it "processes text into classified parts of speech" do
      proc = service._metadata[:processes]
      expect(proc[:what]).to eq(:text)
    end

    it "has inputs and outputs" do
      expect(service._inputs).not_to be_empty
      expect(service._outputs).not_to be_empty
    end
  end

  describe "SongAnalysisService" do
    let(:service) { registry.services[:song_analysis_service] }

    it "is registered as a service" do
      expect(service).not_to be_nil
      expect(service.name).to eq(:song_analysis_service)
    end

    it "runs in main thread" do
      expect(service._runs_in).to eq(:main_thread)
    end

    it "has syllable_counting and rhyme_detection features" do
      text = service.searchable_text
      expect(text).to include("syllable")
      expect(text).to include("rhyme")
    end
  end

  describe "TextStatsService" do
    let(:service) { registry.services[:text_stats_service] }

    it "is registered as a service" do
      expect(service).not_to be_nil
      expect(service.name).to eq(:text_stats_service)
    end

    it "has a purpose about counting" do
      expect(service._purpose).to include("counting")
    end

    it "has grapheme counting in searchable text" do
      text = service.searchable_text
      expect(text).to include("grapheme")
    end
  end

  describe "LocalStorageService" do
    let(:service) { registry.services[:local_storage] }

    it "is registered as a service" do
      expect(service).not_to be_nil
      expect(service.name).to eq(:local_storage)
    end

    it "has persistence-related purpose" do
      expect(service._purpose).to include("persistence")
    end

    it "touches typewriter" do
      targets = service._touches.map { |t| t[:target] }.uniq
      expect(targets).to include(:typewriter)
    end
  end

  describe "SupabaseService" do
    let(:service) { registry.services[:supabase] }

    it "is registered as a service" do
      expect(service).not_to be_nil
      expect(service.name).to eq(:supabase)
    end

    it "depends on local_storage for offline fallback" do
      dep = service._dependencies.find { |d| d[:target] == :local_storage }
      expect(dep).not_to be_nil
      expect(dep[:for]).to eq(:offline_fallback)
    end

    it "touches document_sidebar and toolbar" do
      targets = service._touches.map { |t| t[:target] }.uniq
      expect(targets).to include(:document_sidebar, :toolbar)
    end

    it "has cloud backend purpose" do
      expect(service._purpose).to include("Cloud")
    end
  end

  describe "LocalSyntaxService" do
    let(:service) { registry.services[:local_syntax_service] }

    it "is registered as a service" do
      expect(service).not_to be_nil
      expect(service.name).to eq(:local_syntax_service)
    end

    it "has a purpose about markdown parsing" do
      expect(service._purpose).to include("Markdown")
    end
  end
end
