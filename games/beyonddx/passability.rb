# Beyond DX's player passability is v17.2's: the map's tiles, tileset and events, the bridge, surf and bike state and the
# player's place, nothing else an event sets (0018_Game_Character.rb, 0020_Game_Player.rb, 0022_Game_Map.rb). An event's
# end keeps the probe's answers.
PokeAccess::Game.define("beyonddx") do
  plain_passability
end
