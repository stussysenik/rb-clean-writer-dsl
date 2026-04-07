# frozen_string_literal: true

RSpec.describe CleanWriter::Graph do
  before(:each) { CleanWriter.load_system }

  let(:graph) { described_class.new(CleanWriter.registry) }

  describe "#blast_radius" do
    it "finds dependents of syntax_worker" do
      result = graph.blast_radius(:syntax_worker)
      direct_names = result[:directly_affected].map { |d| d[:name] }
      expect(direct_names).to include(:typewriter)
      expect(direct_names).to include(:local_syntax_service)
      expect(result[:total_blast_radius]).to be > 0
    end

    it "finds dependents of theme_customizer" do
      result = graph.blast_radius(:theme_customizer)
      direct_names = result[:directly_affected].map { |d| d[:name] }
      expect(direct_names).to include(:theme_selector)
    end

    it "returns error for unknown names" do
      result = graph.blast_radius(:nonexistent_thing)
      expect(result).to include(:error)
    end
  end

  describe "#edges" do
    it "returns dependency edges" do
      edges = graph.edges
      depends_on_edges = edges.select { |e| e[:type] == :depends_on }
      expect(depends_on_edges).not_to be_empty
    end

    it "returns touches edges" do
      edges = graph.edges
      touches_edges = edges.select { |e| e[:type] == :touches }
      expect(touches_edges).not_to be_empty
    end

    it "includes typewriter -> syntax_worker dependency" do
      edges = graph.edges
      tw_to_sw = edges.find { |e| e[:from] == :typewriter && e[:to] == :syntax_worker }
      expect(tw_to_sw).not_to be_nil
      expect(tw_to_sw[:type]).to eq(:depends_on)
    end
  end

  describe "#nodes" do
    it "returns all registered definitions as nodes" do
      nodes = graph.nodes
      names = nodes.map { |n| n[:name] }
      expect(names).to include(:clean_writer, :typewriter, :syntax_worker, :design_system)
    end

    it "assigns correct types" do
      nodes = graph.nodes
      system_node = nodes.find { |n| n[:name] == :clean_writer }
      expect(system_node[:type]).to eq(:system)

      mode_node = nodes.find { |n| n[:name] == :song }
      expect(mode_node[:type]).to eq(:mode)
    end
  end

  describe "#to_mermaid" do
    it "generates valid mermaid flowchart" do
      mermaid = graph.to_mermaid
      expect(mermaid).to start_with("flowchart TD")
      expect(mermaid).to include("-->")  # has edges
    end
  end

  describe "#to_json" do
    it "generates valid JSON" do
      json = graph.to_json
      parsed = JSON.parse(json)
      expect(parsed).to include("nodes", "edges")
      expect(parsed["nodes"]).to be_an(Array)
    end
  end
end
