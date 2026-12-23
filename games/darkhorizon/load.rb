# The version Dark Horizon paints in the load screen's corner, said after the save's summary, or alone with no save.
module PokeAccess
  module DarkHorizonLoad
    VERSION_LINE = /\AVersion:/

    # The version as the last load screen painted it, taken once, or nil.
    def self.version
      row = PokeAccess::PaintCapture.take_pairs(:dh_load).find { |r| r[0].to_s =~ VERSION_LINE }
      row ? PokeAccess.clean(row[0]) : nil
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  before("PokemonLoad_Scene", :pbStartScene) { |_s, _a| PokeAccess::PaintCapture.arm(:dh_load) }
  override("PokeAccess::LoadPanel", :summary) do |_mod, original, _args|
    said = [original.call, PokeAccess::DarkHorizonLoad.version].compact
    said.empty? ? nil : said.join(". ")
  end
end
