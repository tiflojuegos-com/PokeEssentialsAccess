# Bag Search & Sort (Hero Legacy): the hint of its key that the bag paints in its corner, said as it opens, and the result
# of a search, which takes the hint's place ("Potion in 2 pockets"), said when it changes. The rows a search leaves are
# read by core's bag reader.
module PokeAccess
  module BagSearchSort
    # Says the corner's line when it changes, queued behind the row; the key's hint only while hints are said.
    # param pairs what the bag painted, as PaintCapture.sample gives it
    def self.corner(scene, pairs)
      row = pairs.find { |r| r[2] == 6 && r[3] == 4 }
      return if row.nil?
      text = PokeAccess.clean(row[0])
      searching = !PokeAccess.ivar(scene, :@search_text).to_s.empty?
      return if text.empty? || !PokeAccess::Cursor.changed?(scene, :bag_search, text)
      return unless searching || PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess::KeyHints.localize(text), false)
    end
  end
end

PokeAccess::Hooks.on_paint("PokemonBag_Scene", :pbRefreshIndexChanged, :optional => true) do |scene, pairs, _a|
  PokeAccess::BagSearchSort.corner(scene, pairs)
end
