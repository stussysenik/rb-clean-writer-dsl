# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Theme DSL" do
  let(:registry) { CleanWriter::Registry.instance }

  describe "DesignSystem" do
    let(:theme) { registry.themes[:design_system] }

    it "is registered as a theme" do
      expect(theme).not_to be_nil
      expect(theme.name).to eq(:design_system)
    end

    it "has a purpose" do
      expect(theme._purpose).to include("design token")
    end

    it "has a file reference" do
      expect(theme._file).to eq("tailwind.config.ts")
    end

    describe "colors" do
      it "captures the color model" do
        expect(theme._colors[:model]).to eq(:oklch)
      end

      it "captures semantic colors" do
        expect(theme._colors[:semantic]).to be_a(Hash)
        expect(theme._colors[:semantic][:bg]).to eq("#FDFBF7")
        expect(theme._colors[:semantic][:text]).to eq("#1a1a1a")
      end

      it "captures contrast ratios" do
        expect(theme._colors[:contrast]).to be_a(Hash)
        expect(theme._colors[:contrast][:minimum]).to eq("2.08:1")
      end
    end

    describe "typography" do
      it "captures the scale type" do
        expect(theme._typography_config[:scale]).to eq(:fluid_clamp)
      end

      it "captures the golden ratio" do
        expect(theme._typography_config[:ratio]).to eq(:golden)
      end

      it "captures font families" do
        expect(theme._typography_config[:fonts]).to be_a(Hash)
      end

      it "captures switchable fonts" do
        expect(theme._typography_config[:switchable]).to include(:inter, :crimson)
      end
    end

    describe "spacing" do
      it "uses golden ratio system" do
        expect(theme._spacing_config[:system]).to eq(:golden_ratio)
      end

      it "has a base value" do
        expect(theme._spacing_config[:base]).to eq("8px")
      end

      it "has the fibonacci-like scale" do
        expect(theme._spacing_config[:scale]).to eq([8, 13, 21, 34, 55, 89])
      end
    end

    describe "effects" do
      it "captures border configuration" do
        expect(theme._effects_config[:borders]).to be_a(Hash)
      end

      it "captures shadow definitions" do
        expect(theme._effects_config[:shadows]).to be_a(Hash)
      end
    end

    describe "presets" do
      it "has 9 theme presets" do
        expect(theme._presets.size).to eq(9)
      end

      it "includes all expected presets" do
        expected = %i[classic blueprint midnight paper sepia terminal ocean forest flexoki]
        expect(theme._presets.keys).to match_array(expected)
      end

      it "has color values for each preset" do
        theme._presets.each do |name, opts|
          expect(opts).to have_key(:bg), "preset #{name} missing :bg"
          expect(opts).to have_key(:text), "preset #{name} missing :text"
        end
      end
    end

    describe "dependencies" do
      it "depends on tailwind" do
        targets = theme._dependencies.map { |d| d[:target] }
        expect(targets).to include(:tailwind)
      end

      it "depends on css_variables" do
        targets = theme._dependencies.map { |d| d[:target] }
        expect(targets).to include(:css_variables)
      end
    end

    describe "touches" do
      it "touches typewriter, toolbar, and theme_selector" do
        targets = theme._touches.map { |t| t[:target] }
        expect(targets).to include(:typewriter, :toolbar, :theme_selector)
      end
    end

    describe "searchable_text" do
      it "includes preset names" do
        text = theme.searchable_text
        expect(text).to include("classic", "blueprint", "midnight")
      end

      it "includes color-related keywords" do
        text = theme.searchable_text
        expect(text).to include("colors", "typography", "spacing")
      end
    end
  end
end
