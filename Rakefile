# frozen_string_literal: true

require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

task default: :spec

desc "Load the system and open an IRB console"
task :console do
  exec "ruby -Ilib -e \"require 'clean_writer'; CleanWriter.load_system; require 'irb'; IRB.start\""
end

desc "Semantic query: rake query['what handles rhyme detection?']"
task :query, [:q] do |_t, args|
  exec "ruby -Ilib bin/query '#{args[:q]}'"
end

desc "Blast radius: rake blast['ThemeCustomizer']"
task :blast, [:component] do |_t, args|
  exec "ruby -Ilib bin/blast_radius '#{args[:component]}'"
end

desc "Dependency graph: rake graph"
task :graph do
  exec "ruby -Ilib bin/graph --format mermaid"
end
