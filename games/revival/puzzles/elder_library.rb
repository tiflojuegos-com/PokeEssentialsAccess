# Biblioteca de los Ancianos, first floor (map 225): the way up is behind a bookshelf a Gastly speaks through (events 1
# and 5 to 19, which a strip on the floor before them wakes, event 39). Four loose sheets of an unfinished ghost story
# (41 to 44) add to var 127, and with the four the shelf reads it, takes fright and is gone (switch 265).
module PokeAccess
  module RevivalLibrary
    SHEETS = (41..44)
    SHELF = [1].concat((5..19).to_a)
  end
end

PokeAccess::Game.define("revival") do
  library = PokeAccess::RevivalLibrary
  mechanic(:state, 225) do
    auto
    name library::SHEETS, :rv_thing_paper
    name library::SHELF, :loc_sign_shelf, :grouped => true, :when => lambda { |_ev| !$game_switches[265] }
    count :rv_library_sheets, :var => 127, :of => 4, :announce => false
    solved { $game_switches[265] }
    hint lambda { PokeAccess::I18n.t($game_variables[127] < 4 ? :rv_library_hint : :rv_library_hint_back) }
  end
end
