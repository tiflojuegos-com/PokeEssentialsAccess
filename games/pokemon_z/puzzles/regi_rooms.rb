# The rooms of Registeel (Sima Ardiente, map 289) and Regice (Gruta Helada, map 245), whose braille inscriptions
# (picture_cues.rb) say what brings each out: a Wailord leading the party as the first is read (switch 562), and the
# Lente de la Verdad, that shows the second (event 26). With the assist, the info key in each room says it.
PokeAccess::Game.define("pokemon_z") do
  mechanic(:state, 289) do
    auto
    active { PokeAccess::Puzzles.assist? && !$game_switches[562] }
    hint lambda { [:z_registeel_hint, { :mon => PokeAccess::Data.species_name(:WAILORD) }] }
  end
  room = at(39, 49, 6, 15)
  mechanic(:state, 245) do
    auto
    active { PokeAccess::Puzzles.assist? && !$game_self_switches[[245, 26, "A"]] && room.call }
    hint lambda { [:z_regice_hint, { :item => PokeAccess::FieldMoves.item_name(:LENSOFTRUTH) }] }
  end
end
