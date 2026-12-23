# Meliuh's Workshop (map 340): four computers the map's tiles draw, each used facing up, shake the place and open the next
# way in, one after another (variable 955, 1 to 4); one already used does nothing. The employees left on the floor are
# drawn by the tiles too.
PokeAccess::Game.define("rejuvenation") do
  computers = { 19 => 1, 25 => 2, 58 => 3, 66 => 4 }
  employees = [15, 16, 17, 21, 22, 37, 38, 39, 40, 41, 62, 63]

  mechanic(:state, 340) do
    auto
    name computers.keys, :loc_sign_computer, :when => lambda { |ev| $game_variables[955].to_i < computers[ev.id] }
  end

  employees.each do |id|
    name_event(lambda { |ev| PokeAccess::Locator.text_speaker(ev) || PokeAccess::I18n.t(:loc_person) }, :map => 340, :event => id)
  end
end
