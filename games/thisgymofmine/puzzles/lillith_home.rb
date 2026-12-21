# Lillith's Home (map 77): Lillith (event 1) asks for a number from 1 to 8 (variable 29) and a favourite place (variable
# 30: a fire, a beach, a meadow) and gives once, by both, a level 5 starter that knows a move it cannot learn: the number
# picks the generation, the place its type. Her self switch A goes on after the gift even when the boxes were full and she
# gave nothing.
module PokeAccess
  module TgomLillith
    GIFTS = {
      1 => [[:CHARMANDER, :WILDCHARGE], [:SQUIRTLE, :SHELLSMASH], [:BULBASAUR, :QUIVERDANCE]],
      2 => [[:CYNDAQUIL, :DRAGONDANCE], [:TOTODILE, :HEADSMASH], [:CHIKORITA, :COSMICPOWER]],
      3 => [[:TORCHIC, :EXTREMESPEED], [:MUDKIP, :SLUDGEWAVE], [:TREECKO, :STONEEDGE]],
      4 => [[:CHIMCHAR, :WILDCHARGE], [:PIPLUP, :BRAVEBIRD], [:TURTWIG, :ROTOTILLER]],
      5 => [[:TEPIG, :HEADSMASH], [:OSHAWOTT, :EXTREMESPEED], [:SNIVY, :SWORDSDANCE]],
      6 => [[:FENNEKIN, :QUIVERDANCE], [:FROAKIE, :METEORMASH], [:CHESPIN, :HEADSMASH]],
      7 => [[:LITTEN, :ICICLECRASH], [:POPPLIO, :QUIVERDANCE], [:ROWLET, :FLAREBLITZ]],
      8 => [[:SCORBUNNY, :PLAYROUGH], [:SOBBLE, :EARTHPOWER], [:GROOKEY, :FIREBLAST]]
    }

    # The three gifts of the number chosen, in the order the second question lists the places; nil before a number.
    def self.gifts
      row = GIFTS[$game_variables[29].to_i]
      return nil unless row
      list = row.map do |species, move|
        PokeAccess::I18n.t(:tgom_lillith_gift, :species => PokeAccess::Data.species_name(species),
                                               :move => PokeAccess::Data.move_name(move))
      end
      [:tgom_lillith_gifts, { :list => list.join(", ") }]
    end
  end
end

PokeAccess::Game.define("thisgymofmine") do
  lillith = PokeAccess::TgomLillith
  mechanic(:state, 77) do
    auto
    on_reach 1, { :text => /choose a number/i }, :tgom_lillith_number, :assist => true
    on_reach 1, { :text => /most comfortable/i }, lambda { lillith.gifts }, :assist => true
    solved(nil, :quiet => true) { $game_self_switches[[77, 1, "A"]] }
    hint :tgom_lillith_hint
  end
end
