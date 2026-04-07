# frozen_string_literal: true

require "sinatra/base"
require "json"
require "rack/cors"

class BrainApp < Sinatra::Base
  use Rack::Cors do
    allow do
      origins "*"
      resource "*", headers: :any, methods: [:get, :post, :options]
    end
  end

  set :views, File.join(__dir__, "views")
  set :public_folder, File.join(__dir__, "public")

  helpers do
    def registry
      CleanWriter.registry
    end

    def json_response(data)
      content_type :json
      JSON.pretty_generate(data)
    end
  end

  # ── HTML Routes (Humans) ─────────────────────────────

  get "/" do
    @stats = registry.stats
    @presets = registry.themes[:design_system]&._presets || {}
    erb :index
  end

  # ── JSON API Routes (Agents) ─────────────────────────

  # POST /api/query  { "q": "what handles rhyme detection?" }
  post "/api/query" do
    body = JSON.parse(request.body.read) rescue {}
    question = body["q"].to_s.strip
    halt 400, json_response(error: "Missing 'q' parameter") if question.empty?

    results = CleanWriter::QueryEngine.new(registry).query(question)
    json_response(query: question, results: results.map { |r| symbolize(r) })
  end

  # POST /api/ask  { "q": "what happens when you type in typewriter mode?" }
  post "/api/ask" do
    body = JSON.parse(request.body.read) rescue {}
    question = body["q"].to_s.strip
    halt 400, json_response(error: "Missing 'q' parameter") if question.empty?

    answer = CleanWriter::AnswerEngine.new(registry).answer(question)
    json_response(
      query: question,
      type: answer[:type].to_s,
      answer: answer[:answer],
      sources: (answer[:sources] || []).map { |s| symbolize(s) }
    )
  end

  # GET /api/blast/:name
  get "/api/blast/:name" do
    result = CleanWriter::Graph.new(registry).blast_radius(params[:name])
    json_response(stringify_result(result))
  end

  # GET /api/graph
  get "/api/graph" do
    graph = CleanWriter::Graph.new(registry)
    format = params[:format] || "json"

    case format
    when "mermaid"
      content_type :text
      graph.to_mermaid
    when "terminal"
      content_type :text
      graph.to_terminal
    else
      content_type :json
      graph.to_json
    end
  end

  # GET /api/definitions
  get "/api/definitions" do
    defs = registry.all_flat.map do |_k, d|
      {
        name: d.name.to_s,
        type: type_label(d),
        purpose: d.respond_to?(:_purpose) ? d._purpose : nil,
        file: d.respond_to?(:_file) ? d._file : nil
      }.compact
    end
    json_response(definitions: defs, stats: registry.stats.transform_keys(&:to_s))
  end

  # GET /api/definition/:name
  get "/api/definition/:name" do
    defn = registry.find(params[:name].to_sym)
    halt 404, json_response(error: "Not found: #{params[:name]}") unless defn

    data = {
      name: defn.name.to_s,
      type: type_label(defn),
      purpose: defn.respond_to?(:_purpose) ? defn._purpose : nil,
      file: defn.respond_to?(:_file) ? defn._file : nil,
      notes: defn.respond_to?(:_notes) ? defn._notes : [],
      dependencies: defn.respond_to?(:_dependencies) ? defn._dependencies.uniq.map { |d|
        { target: d[:target].to_s, for: d[:for]&.to_s }.compact
      } : [],
      touches: defn.respond_to?(:_touches) ? defn._touches.uniq.map { |t|
        { target: t[:target].to_s, updates: t[:updates]&.to_s }.compact
      } : []
    }.compact
    json_response(data)
  end

  # GET /api/stats
  get "/api/stats" do
    json_response(registry.stats.transform_keys(&:to_s))
  end

  private

  def type_label(definition)
    case definition
    when Class
      if definition < CleanWriter::DSL::Mode then "mode"
      elsif definition < CleanWriter::DSL::Component then "component"
      elsif definition < CleanWriter::DSL::Service then "service"
      elsif definition < CleanWriter::DSL::Store then "store"
      elsif definition < CleanWriter::DSL::Theme then "theme"
      elsif definition < CleanWriter::DSL::Motion then "motion"
      elsif definition < CleanWriter::DSL::Layout then "layout"
      elsif definition < CleanWriter::DSL::System then "system"
      else "unknown"
      end
    when CleanWriter::DSL::Concern then "concern"
    else "unknown"
    end
  end

  def symbolize(hash)
    hash.each_with_object({}) { |(k, v), h| h[k.to_s] = v.is_a?(Symbol) ? v.to_s : v }
  end

  def stringify_result(hash)
    hash.each_with_object({}) do |(k, v), h|
      key = k.to_s
      h[key] = case v
               when Symbol then v.to_s
               when Array then v.map { |i| i.is_a?(Hash) ? stringify_result(i) : (i.is_a?(Symbol) ? i.to_s : i) }
               when Hash then stringify_result(v)
               else v
               end
    end
  end
end
