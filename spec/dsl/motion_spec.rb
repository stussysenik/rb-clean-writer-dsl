# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Motion DSL" do
  let(:registry) { CleanWriter::Registry.instance }

  describe "MotionSystem" do
    let(:motion) { registry.motions[:motion_system] }

    it "is registered as a motion" do
      expect(motion).not_to be_nil
      expect(motion.name).to eq(:motion_system)
    end

    it "has a purpose" do
      expect(motion._purpose).to include("transitions")
    end

    describe "timings" do
      it "has 4 timing tokens" do
        expect(motion._timings.size).to eq(4)
      end

      it "defines instant, fast, normal, slow" do
        expect(motion._timings[:instant]).to eq("50ms")
        expect(motion._timings[:fast]).to eq("120ms")
        expect(motion._timings[:normal]).to eq("220ms")
        expect(motion._timings[:slow]).to eq("400ms")
      end
    end

    describe "easings" do
      it "has 4 easing curves" do
        expect(motion._easings.size).to eq(4)
      end

      it "includes cubic-bezier values" do
        expect(motion._easings[:default]).to include("cubic-bezier")
        expect(motion._easings[:out]).to include("cubic-bezier")
        expect(motion._easings[:bounce]).to include("cubic-bezier")
      end

      it "includes GSAP spring" do
        expect(motion._easings[:spring]).to include("GSAP")
      end
    end

    describe "animations" do
      it "has 6 animations" do
        expect(motion._animations.size).to eq(6)
      end

      it "defines harmonica_gesture animation" do
        expect(motion._animations).to have_key(:harmonica_gesture)
      end

      it "defines drag_to_trash animation" do
        expect(motion._animations).to have_key(:drag_to_trash)
      end

      it "defines all expected animation names" do
        expected = %i[harmonica_gesture drag_to_trash syntax_glow theme_switch toast_notification fold_tab]
        expect(motion._animations.keys).to match_array(expected)
      end
    end

    describe "kill_switches" do
      it "has kill switches for accessibility" do
        expect(motion._kill_switches).not_to be_empty
      end

      it "respects prefers-reduced-motion" do
        expect(motion._kill_switches.first).to include("prefers-reduced-motion")
      end
    end

    describe "dependencies" do
      it "depends on gsap" do
        targets = motion._dependencies.map { |d| d[:target] }
        expect(targets).to include(:gsap)
      end

      it "depends on css_transitions" do
        targets = motion._dependencies.map { |d| d[:target] }
        expect(targets).to include(:css_transitions)
      end
    end

    describe "touches" do
      it "touches harmonica_gesture, animated_trash_bin, syntax_panel" do
        targets = motion._touches.map { |t| t[:target] }
        expect(targets).to include(:harmonica_gesture, :animated_trash_bin, :syntax_panel)
      end
    end

    describe "searchable_text" do
      it "includes motion-related keywords" do
        text = motion.searchable_text
        expect(text).to include("motion", "animation", "transition")
      end

      it "includes timing names" do
        text = motion.searchable_text
        expect(text).to include("instant", "fast", "normal", "slow")
      end

      it "includes animation names" do
        text = motion.searchable_text
        expect(text).to include("harmonica_gesture", "drag_to_trash")
      end
    end
  end
end
