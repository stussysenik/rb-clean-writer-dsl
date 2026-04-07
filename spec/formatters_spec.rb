# frozen_string_literal: true

require "spec_helper"
require "json"

RSpec.describe "Formatters" do
  let(:graph) { CleanWriter.graph }

  describe CleanWriter::Formatters::Terminal do
    let(:formatter) { described_class.new(graph) }

    describe "#render" do
      let(:output) { formatter.render }

      it "starts with the system graph header" do
        expect(output).to include("=== Clean Writer System Graph ===")
      end

      it "groups nodes by type" do
        expect(output).to include("--- SYSTEMS ---")
        expect(output).to include("--- COMPONENTS ---")
        expect(output).to include("--- MODES ---")
        expect(output).to include("--- SERVICES ---")
      end

      it "lists node names" do
        expect(output).to include("typewriter")
        expect(output).to include("design_system")
      end

      it "shows edges with arrows" do
        expect(output).to include("--- EDGES ---")
        expect(output).to include("-->")  # depends_on arrow
      end

      it "shows touches edges with wavy arrows" do
        expect(output).to include("~~>")
      end
    end

    describe "#render_blast_radius" do
      let(:result) { graph.blast_radius("syntax_worker") }
      let(:output) { formatter.render_blast_radius(result) }

      it "shows the target name" do
        expect(output).to include("syntax_worker")
      end

      it "shows direct dependencies" do
        expect(output).to include("Direct")
      end

      it "shows transitive dependencies" do
        expect(output).to include("Transitive")
      end

      it "shows total count" do
        expect(output).to include("definitions affected")
      end
    end

    describe "#render_query" do
      let(:engine) { CleanWriter::QueryEngine.new(CleanWriter.registry) }
      let(:results) { engine.query("rhyme detection") }
      let(:output) { formatter.render_query(results) }

      it "shows query results header" do
        expect(output).to include("=== Query Results ===")
      end

      it "shows numbered results with scores" do
        expect(output).to match(/1\. .+ score: \d+/)
      end
    end
  end

  describe CleanWriter::Formatters::Json do
    let(:formatter) { described_class.new(graph) }
    let(:output) { formatter.render }
    let(:parsed) { JSON.parse(output) }

    it "produces valid JSON" do
      expect { parsed }.not_to raise_error
    end

    it "has a nodes array" do
      expect(parsed["nodes"]).to be_an(Array)
      expect(parsed["nodes"].size).to be > 0
    end

    it "has an edges array" do
      expect(parsed["edges"]).to be_an(Array)
      expect(parsed["edges"].size).to be > 0
    end

    it "nodes have name and type" do
      node = parsed["nodes"].first
      expect(node).to have_key("name")
      expect(node).to have_key("type")
    end

    it "edges have from, to, and type" do
      edge = parsed["edges"].first
      expect(edge).to have_key("from")
      expect(edge).to have_key("to")
      expect(edge).to have_key("type")
    end
  end

  describe CleanWriter::Formatters::Mermaid do
    let(:formatter) { described_class.new(graph) }
    let(:output) { formatter.render }

    it "starts with flowchart TD" do
      expect(output).to start_with("flowchart TD")
    end

    it "contains node definitions with IDs" do
      expect(output).to match(/n\d+/)
    end

    it "contains dependency edges with arrows" do
      expect(output).to include("-->")
    end

    it "contains touches edges with dotted arrows" do
      expect(output).to include("-.->")
    end

    it "uses different shapes for different types" do
      # Modes use (["name"]) shape, components use [/"name"/]
      expect(output).to match(/\(\["/)   # mode shape opening
      expect(output).to match(/\[\/\"/)  # component shape opening
    end

    it "includes style definitions" do
      expect(output).to include("style n")
      expect(output).to include("fill:#")
    end

    it "generates a node definition for each registered definition" do
      # Each node gets exactly one definition line like '  n1["name"]'
      node_defs = output.scan(/^\s+n\d+[\[\(>\{\\]/).size
      expect(node_defs).to eq(graph.nodes.size)
    end
  end
end
