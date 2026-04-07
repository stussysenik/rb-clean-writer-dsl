# frozen_string_literal: true

RSpec.describe "Components" do
  before(:each) { CleanWriter.load_system }

  it "registers all components" do
    names = CleanWriter.registry.components.keys
    expect(names).to include(
      :typewriter, :syntax_panel, :theme_customizer, :theme_selector,
      :animated_trash_bin, :document_sidebar, :toolbar, :analysis_drawer,
      :harmonica_gesture, :drag_to_trash
    )
  end

  describe "Typewriter component" do
    let(:component) { CleanWriter.registry.components[:typewriter] }

    it "depends on syntax_worker" do
      dep_targets = component._dependencies.map { |d| d[:target] }
      expect(dep_targets).to include(:syntax_worker)
    end

    it "has children" do
      child_names = component._children.map { |c| c[:name] }
      expect(child_names).to include(:syntax_glow, :cursor)
    end

    it "has props" do
      expect(component._props).to include(:mode, :content, :on_change)
    end

    it "emits events" do
      event_names = component._emits.map { |e| e[:event] }
      expect(event_names).to include(:text_changed, :stats_updated)
    end
  end

  describe "ThemeCustomizer component" do
    let(:component) { CleanWriter.registry.components[:theme_customizer] }

    it "has a file path" do
      expect(component._file).to eq("src/components/ThemeCustomizer/")
    end

    it "has children for color editing" do
      child_names = component._children.map { |c| c[:name] }
      expect(child_names).to include(:hex_input, :color_swatch, :quick_color_picker)
    end
  end

  describe "AnalysisDrawer component" do
    let(:component) { CleanWriter.registry.components[:analysis_drawer] }

    it "depends on song_analysis_service" do
      dep_targets = component._dependencies.map { |d| d[:target] }
      expect(dep_targets).to include(:song_analysis_service)
    end

    it "has harmonica gesture in ui_behavior" do
      ub = component._ui_behavior_block
      expect(ub.rules[:gesture]).to be_an(Array)
      expect(ub.rules[:gesture].first[:name]).to eq(:harmonica)
    end
  end
end
