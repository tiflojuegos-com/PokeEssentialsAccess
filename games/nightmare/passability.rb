# Nightmare's player passability is v20.1's own Game_Map#playerPassable?: the map's tiles, tileset and events, the
# bridge, surf and bike state and the player's place, nothing else an event sets; its Following Pokemon EX only stops
# other events. So an event's end keeps the probe's answers.
PokeAccess::Game.define("nightmare") do
  plain_passability
end
