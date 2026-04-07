# frozen_string_literal: true

RSpec.describe "System loading" do
  before(:each) do
    CleanWriter.load_system
  end

  it "loads without error" do
    expect(CleanWriter.registry.loaded?).to be true
  end

  it "registers the correct number of definitions" do
    stats = CleanWriter.registry.stats
    expect(stats[:systems]).to eq(1)
    expect(stats[:modes]).to eq(4)
    expect(stats[:components]).to eq(10)
    expect(stats[:services]).to eq(6)
    expect(stats[:themes]).to eq(1)
    expect(stats[:motions]).to eq(1)
    expect(stats[:layouts]).to eq(2)
  end

  it "registers the CleanWriterSystem" do
    system = CleanWriter.registry.systems[:clean_writer]
    expect(system).not_to be_nil
    expect(system.name).to eq(:clean_writer)
    expect(system._purpose).to include("Distraction-free")
  end

  it "registers all 4 writing modes" do
    modes = CleanWriter.registry.modes
    expect(modes.keys).to contain_exactly(:typewriter, :markdown, :code, :song)
  end
end

RSpec.describe CleanWriterSystem do
  before(:each) { CleanWriter.load_system }

  it "has integrations" do
    expect(described_class._integrations).to include(:supabase, :shiki, :compromise, :cmu_dict)
  end

  it "has 4 modes" do
    expect(described_class._modes).to contain_exactly(:typewriter, :markdown, :code, :song)
  end

  it "has deployment config" do
    expect(described_class._metadata[:deploys_to]).to include(target: :vercel)
  end
end
