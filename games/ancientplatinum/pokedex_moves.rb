# Ancient Platinum turns the Pokedex entry's area page into the species' moves by level (drawPageArea in
# 03_UI_Changes.rb, its tab renamed "MOVES"): two columns of level and move, from the moves its data lists. Core's area
# reading would join those cells as one list and add the places a stock area page lights.
module PokeAccess
  module APDexMoves
    # The moves the page lists for the species and form on screen, each with its level, as its data gives them.
    def self.text(scene)
      pair = PokeAccess::PokedexInfoV21.species_and_name(scene)
      return nil unless pair
      data, name = pair
      rows = (data.moves || []).map do |m|
        PokeAccess::I18n.t(:ap_dex_move, :level => m[0], :move => (GameData::Move.get(m[1]).name rescue m[1].to_s))
      end
      PokeAccess::I18n.t(:ap_dex_moves, :name => name, :list => rows.join("; "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  override("PokeAccess::PokedexInfoV21", :page_text) do |mod, original, args|
    mod.page_id(args[0], args[1]) == :page_area ? PokeAccess::APDexMoves.text(args[0]) : original.call
  end
end
