# This Gym of Mine's player passability is the stock v18 one: the map's tiles, tileset and events, the bridge, surf and
# bike state and the player's place, nothing else an event sets (checked against its scripts), so an event's end keeps
# the probe's answers.
PokeAccess::Game.define("thisgymofmine") do
  plain_passability
end
