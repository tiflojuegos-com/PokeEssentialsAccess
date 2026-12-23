# Abandoned Apartments (map 196): each door asks for the key picked up last (variable 629), and each key is hidden, with
# nothing drawn, in the room the key before it opens: 1F, 1D, 2F, 2C, 2D and 1C.
PokeAccess::Game.define("rejuvenation") do
  keys = { 13 => 1, 25 => 4, 29 => 6, 49 => 8, 55 => 11, 57 => 14 }
  mechanic(:state, 196) do
    auto
    name keys.keys, :rjv_hidden_key, :assist => true, :when => lambda { |ev| $game_variables[629].to_i < keys[ev.id] }
  end
end
