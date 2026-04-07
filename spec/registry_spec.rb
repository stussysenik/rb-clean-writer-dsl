# frozen_string_literal: true

require "spec_helper"

RSpec.describe CleanWriter::Registry do
  let(:registry) { described_class.instance }

  describe "#stats" do
    it "returns counts for all types" do
      stats = registry.stats
      expect(stats).to have_key(:systems)
      expect(stats).to have_key(:components)
      expect(stats).to have_key(:services)
      expect(stats).to have_key(:modes)
      expect(stats).to have_key(:themes)
      expect(stats).to have_key(:motions)
      expect(stats).to have_key(:layouts)
    end

    it "has correct counts after loading" do
      stats = registry.stats
      expect(stats[:systems]).to eq(1)
      expect(stats[:modes]).to eq(4)
      expect(stats[:themes]).to eq(1)
      expect(stats[:motions]).to eq(1)
      expect(stats[:layouts]).to eq(2)
    end
  end

  describe "#loaded?" do
    it "is true after load_system" do
      expect(registry.loaded?).to be true
    end
  end

  describe "#find" do
    it "finds by symbol name" do
      result = registry.find(:typewriter)
      expect(result).not_to be_nil
    end

    it "returns nil for unknown names" do
      result = registry.find(:nonexistent_thing)
      expect(result).to be_nil
    end
  end

  describe "#find_by_keyword" do
    it "finds definitions by keyword" do
      results = registry.find_by_keyword("rhyme")
      expect(results).not_to be_empty
    end

    it "is case-insensitive" do
      upper = registry.find_by_keyword("RHYME")
      lower = registry.find_by_keyword("rhyme")
      expect(upper.map(&:name)).to eq(lower.map(&:name))
    end

    it "returns empty for nonsense keywords" do
      results = registry.find_by_keyword("xyzzyplugh")
      expect(results).to be_empty
    end
  end

  describe "#all_flat" do
    it "returns all definitions in a single hash" do
      flat = registry.all_flat
      expect(flat).to be_a(Hash)
      expect(flat.size).to be > 20  # 24+ definitions
    end
  end

  describe "#all" do
    it "returns definitions grouped by type" do
      grouped = registry.all
      expect(grouped.keys).to match_array(%i[systems components services stores modes themes motions layouts concerns])
    end
  end

  describe "#clear!" do
    it "empties all collections" do
      registry.clear!
      expect(registry.all_flat).to be_empty
      expect(registry.loaded?).to be false
      # Reload for subsequent tests
      CleanWriter.load_system
    end
  end
end
