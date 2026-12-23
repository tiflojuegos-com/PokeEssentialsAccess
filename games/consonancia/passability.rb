# Consonancia's player passability is Essentials 21.1's (Game_Player#passable? and Game_Map#playerPassable?, 0047 and 0043):
# the map's tiles, tileset and events, the bridge, surf and bike state and the player's place. Following Pokemon EX only
# stops other events. An event's end keeps the probe's answers.
PokeAccess::Game.define("consonancia") do
  plain_passability
end
