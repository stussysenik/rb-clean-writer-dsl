# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("lib", __dir__)
require "clean_writer"
require_relative "app"

CleanWriter.load_system
run BrainApp
