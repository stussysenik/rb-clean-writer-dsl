# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Layout DSL" do
  let(:registry) { CleanWriter::Registry.instance }

  describe "ResponsiveLayout" do
    let(:layout) { registry.layouts[:responsive_layout] }

    it "is registered as a layout" do
      expect(layout).not_to be_nil
      expect(layout.name).to eq(:responsive_layout)
    end

    it "has a purpose" do
      expect(layout._purpose).to include("Responsive")
    end

    describe "breakpoints" do
      it "has 4 breakpoints" do
        expect(layout._breakpoints.size).to eq(4)
      end

      it "defines mobile, tablet, desktop, wide" do
        expect(layout._breakpoints.keys).to match_array(%i[mobile tablet desktop wide])
      end

      it "mobile breakpoint has max 640" do
        expect(layout._breakpoints[:mobile][:max]).to eq(640)
      end

      it "all breakpoints have padding" do
        layout._breakpoints.each do |name, opts|
          expect(opts[:padding]).not_to be_nil, "breakpoint #{name} missing padding"
        end
      end
    end

    describe "container" do
      it "has a max-width of 800px" do
        expect(layout._container_config[:max_width]).to eq("800px")
      end

      it "has auto margin" do
        expect(layout._container_config[:margin]).to eq("0 auto")
      end
    end

    describe "PWA configuration" do
      it "has PWA config" do
        expect(layout._pwa_config).not_to be_empty
      end

      it "has service worker configuration" do
        expect(layout._pwa_config[:service_worker]).to eq(:auto_register)
      end

      it "supports full offline mode" do
        expect(layout._pwa_config[:offline_mode]).to eq(:full)
      end

      it "is installable" do
        expect(layout._pwa_config[:installable]).to eq(true)
      end
    end

    describe "ui_behavior" do
      it "has touch target specification" do
        expect(layout._ui_behavior_block).not_to be_nil
      end
    end

    describe "dependencies" do
      it "depends on tailwind" do
        targets = layout._dependencies.map { |d| d[:target] }
        expect(targets).to include(:tailwind)
      end

      it "depends on service_worker" do
        targets = layout._dependencies.map { |d| d[:target] }
        expect(targets).to include(:service_worker)
      end
    end
  end

  describe "KeyboardShortcuts" do
    let(:shortcuts) { registry.layouts[:keyboard_shortcuts] }

    it "is registered as a layout" do
      expect(shortcuts).not_to be_nil
      expect(shortcuts.name).to eq(:keyboard_shortcuts)
    end

    it "depends on tanstack_hotkeys" do
      targets = shortcuts._dependencies.map { |d| d[:target] }
      expect(targets).to include(:tanstack_hotkeys)
    end

    it "has notes about keyboard management" do
      expect(shortcuts._notes.any? { |n| n.include?("keyboard") }).to be true
    end
  end
end
