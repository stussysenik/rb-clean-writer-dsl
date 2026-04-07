# frozen_string_literal: true

RSpec.describe CleanWriter::QueryEngine do
  before(:each) { CleanWriter.load_system }

  let(:engine) { described_class.new(CleanWriter.registry) }

  it "finds song_analysis_service for 'rhyme detection'" do
    results = engine.query("what handles rhyme detection?")
    top_names = results.first(3).map { |r| r[:name] }
    expect(top_names).to include(:song_analysis_service)
  end

  it "finds syntax_worker for 'NLP parts of speech'" do
    results = engine.query("NLP parts of speech")
    top_names = results.first(3).map { |r| r[:name] }
    expect(top_names).to include(:syntax_worker)
  end

  it "finds design_system for 'golden ratio spacing'" do
    results = engine.query("golden ratio spacing")
    top_names = results.first(3).map { |r| r[:name] }
    expect(top_names).to include(:design_system)
  end

  it "finds typewriter for 'forward only'" do
    results = engine.query("forward only typing")
    top_names = results.first(3).map { |r| r[:name] }
    expect(top_names).to include(:typewriter)
  end

  it "finds motion_system for 'animation'" do
    results = engine.query("animation transitions")
    top_names = results.first(3).map { |r| r[:name] }
    expect(top_names).to include(:motion_system)
  end

  it "returns scored results sorted by relevance" do
    results = engine.query("syllable counting CMU dictionary")
    expect(results.first[:score]).to be >= results.last[:score]
  end

  it "returns empty results for nonsense queries" do
    results = engine.query("xyzzy frobnicator")
    expect(results).to be_empty
  end
end
