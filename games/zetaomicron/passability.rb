# Zeta's and Omicron's player passability (Game_Player#passable? in 0015, Game_Character#passableEx? in 0011 and
# Game_Map#passable? in 0009) reads the map's tiles, tileset and events, the bridge, surf and bike state and the player's
# place, nothing else an event sets. An event's end keeps the probe's answers.
PokeAccess::Game.define("zetaomicron") do
  plain_passability
end
