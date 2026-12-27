# Boots a test process for one engine (PA_ENGINE: gen6 by default, gamedata): the engine stubs, the shared helpers,
# minitest and the base test case; then the mod with the engine's harness profile, its language tables read from the
# repo up front (each is cached from the folder it is first read in, and some tests run from a scratch one) and its
# speech captured, and what each test file changes of it kept to that file's classes (Isolation). With PA_COVERAGE set
# (tools/coverage.rb), the mod's line and branch coverage is written to <PA_COVERAGE>_<engine>.json.
if ENV["PA_COVERAGE"]
  require "coverage"
  require "json"
  Coverage.setup(:lines => true, :branches => true, :eval => true)
  Coverage.resume
  at_exit do
    root = File.expand_path("..", File.dirname(__FILE__)).tr("\\", "/") + "/"
    out = {}
    Coverage.result.each do |path, cov|
      rel = path.tr("\\", "/").sub(root, "")
      next unless rel =~ %r{\A(core|games|plugins|loader)/}
      branches = {}
      (cov[:branches] || {}).each { |cond, targets| targets.each { |t, n| branches["#{cond.inspect}|#{t.inspect}"] = n } }
      out[rel] = { "lines" => cov[:lines], "branches" => branches }
    end
    File.write("#{ENV['PA_COVERAGE']}_#{ENV['PA_ENGINE'] || 'gen6'}.json", JSON.generate(out))
  end
end

SUPPORT = File.expand_path("support", File.dirname(__FILE__))
require File.join(SUPPORT, "harness")
%w[speak_capture reset poke_builder world_builder tile_world side_world grounds engine_helpers hpa_helpers route_helpers
   puzzle_maps guide_helpers sound_helpers replay game_functions typed_entries arity_net lang_parity read_only_store
   two_copies isolation].each { |f| require File.join(SUPPORT, f) }
require "minitest"
require File.join(SUPPORT, "test_case")
require File.join(SUPPORT, "profile_process")

PROFILE = ENGINE == :gamedata ? "anil" : "pokemon_z"

load_errors = Harness.load_all(PROFILE)
unless load_errors.empty?
  puts "[#{ENGINE}] the mod failed to load:"
  load_errors.first(10).each { |e| puts "  #{e}" }
  exit 1
end
PokeAccess::I18n.available_languages.each { |code| PokeAccess::I18n.table(code) }
# The pushes' search is held to its states alone here: by its seconds, meant for a slow game, a loaded machine would give up
# a route that the same test finds on an idle one.
PokeAccess::Routes::Pushes.send(:remove_const, :SECONDS)
PokeAccess::Routes::Pushes.const_set(:SECONDS, 600)
SpeakCapture.install
SpeakCapture.clear_all
Isolation.start
