# Pirámides Origen: the stones and statues that ask for what the player carries. The inscription on each stone of maps 28 and 34 and
# on the statue of map 189 (event 9) speaks of gifts, each the one of a Pokémon that has to be in the party; the statue of map 31
# (event 17) and the bare spot by it (event 18) only give off an energy, for Jedmed's gift. With the assist, what each one waits for is
# said after its text. The statues go by a name in place of their graphic's file name; failing costs nothing.
module PokeAccess
  module ArmoniaPyramids
    # The Pokémon each inscription asks for, by map and event, in the order it speaks of their gifts.
    INSCRIPTIONS = {
      28 => { 4 => [:UNVOLTA, :UNYMPHA], 5 => [:UNIGNIS] },
      34 => { 27 => [:UNVOLTA, :UNYMPHA, :UNCIMEX], 30 => [:UNVOLTA, :UNAQUA, :UNIGNIS] },
      189 => { 9 => [:UNVOLTA, :UNIGNIS, :UNAQUA, :UNCIMEX, :UNYMPHA] }
    }
    # The words an inscription ends on.
    LAST_WORDS = /abrirte paso|durmiente/

    # The answer to an inscription: its Pokémon by the names the game gives them.
    def self.answer(species)
      [:puzzle_answer, { :a => species.map { |s| PokeAccess::Data.species_name(s).to_s }.join(", ") }]
    end

    # What the statue's energy waits for, or nil with it in the bag, when the page offers to use it.
    def self.gift
      return nil if $PokemonBag.pbHasItem?(:MEGDED)
      [:puzzle_answer, { :a => PokeAccess::Data.item_name(:MEGDED).to_s }]
    end
  end
end

PokeAccess::Game.define("armonia") do
  pyramids = PokeAccess::ArmoniaPyramids
  statues = { 31 => 17, 189 => 9 }

  [28, 31, 34, 189].each do |map|
    mechanic(:state, map) do
      auto
      name statues[map], :arm_origen_statue if statues[map]
      (pyramids::INSCRIPTIONS[map] || {}).each do |stone, species|
        on_reach stone, { :text => pyramids::LAST_WORDS }, lambda { pyramids.answer(species) }, :assist => true
      end
      on_reach [17, 18], { :text => 0 }, lambda { pyramids.gift }, :assist => true if map == 31
    end
  end
end
