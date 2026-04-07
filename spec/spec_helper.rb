# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "clean_writer"

# Load the system once — the registry gets cleared between tests
# but the classes stay defined
CleanWriter.load_system

RSpec.configure do |config|
  config.before(:each) do
    CleanWriter::Registry.instance.clear!
    CleanWriter.load_system
  end
end
