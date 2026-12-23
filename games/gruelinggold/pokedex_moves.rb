# Grueling Gold turns the Pokedex entry's area page into the moves its species learns by level (drawPageArea in 02_UI.rb):
# columns of level and move, painted one after the other. Core's area reading would join the cells as one list and add
# the places a stock area page lights.
module PokeAccess
  module GgDexMoves
    # The page as painted: each level with the move on its row, under the species' name.
    def self.text(scene)
      pair = PokeAccess::PokedexInfoV21.species_and_name(scene)
      return nil unless pair
      PokeAccess::I18n.t(:ap_dex_moves, :name => pair[1], :list => rows(PokeAccess::PokedexInfoV21.painted_pairs).join("; "))
    end

    # The level and move rows among the page's painted texts: a number followed by a text at its height.
    # param pairs the capture as [text, source, x, y]
    def self.rows(pairs)
      out = []
      Array(pairs).each_cons(2) do |level, move|
        next unless level[0].to_s =~ /\A\d+\z/ && level[3] == move[3]
        out.push(PokeAccess::I18n.t(:ap_dex_move, :level => level[0], :move => PokeAccess.clean(move[0])))
      end
      out
    end
  end
end

PokeAccess::Game.define("gruelinggold") do
  override("PokeAccess::PokedexInfoV21", :page_text) do |mod, original, args|
    mod.page_id(args[0], args[1]) == :page_area ? PokeAccess::GgDexMoves.text(args[0]) : original.call
  end
end
