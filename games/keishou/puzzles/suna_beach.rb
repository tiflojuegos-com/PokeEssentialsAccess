# Suna Beach (map 94): the metal plate that shuts Fini Cavern has five sockets with no graphic. Each takes any gem and a gem
# can be taken off, but only the gem of its own colour counts towards var 42; five open the gate. The sockets are named with
# the gem drawn on them, a tile for each colour, and the assist adds which one each asks for and the count, which the game's
# own message hides.
PokeAccess::Game.define("keishou") do
  asked = { 5 => :BLUEGEM, 6 => :REDGEM, 7 => :PURPLEGEM, 8 => :YELLOWGEM, 9 => :GREENGEM }
  drawn = { 1874 => :REDGEM, 1875 => :YELLOWGEM, 1876 => :GREENGEM, 1877 => :BLUEGEM, 1879 => :PURPLEGEM }
  gem = lambda { |id| PokeAccess::FieldMoves.item_name(id) }
  mechanic(:state, 94) do
    auto
    name asked.keys, lambda { |ev|
      held = drawn[ev.tile_id]
      socket = held ? [:ks_socket_with, { :gem => gem.call(held) }] : :ks_socket
      next socket unless PokeAccess::Puzzles.assist?
      [:ks_socket_asks, { :socket => PokeAccess::Puzzles.label_of(socket), :gem => gem.call(asked[ev.id]) }]
    }
    count :ks_sockets_set, :var => 42, :of => 5, :assist => true, :reset => ""
    solved { $game_variables[42] >= 5 }
    arrival_hint :ks_sockets_rule
  end
end
