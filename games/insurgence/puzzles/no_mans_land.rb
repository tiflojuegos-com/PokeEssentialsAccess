# No Man's Land (map 530): the way from the south entrance to the Alpha Temple is climbs and boulders the routes take.
# North of the climb at 46,41 a ledge of its own holds a Big Nugget (event 115, at 37,40) behind boulders and rocks to
# smash; the hint gives the next push toward it from where the boulders stand, while the player is on that ledge and the
# item is there. The boulders go back as the map loads: down the same climb, the cave at 44,43 (map 832) is at hand; the
# one at 40,40 only leads to a pocket.
PokeAccess::Game.define("insurgence") do
  taken = lambda { $game_self_switches[[530, 115, "A"]] }
  ledge = { :box => [37, 54, 38, 40], :goal => [[37, 39]], :out => [[46, 40]], :breaks => true }
  rocks = PokeAccess::RockRoom.new(ledge, :ins_nml_nugget, :ins_nml_again) { !taken.call }
  mechanic(:state, 530) do
    auto
    active { !taken.call }
    spot rocks.spot
    phase(*rocks.phase)
    hint rocks.hint
    solved(nil, :quiet => true) { taken.call }
  end
end
