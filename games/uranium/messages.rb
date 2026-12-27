# Uranium's system messages (Kernel.pbMessageDisplaySystem, behind Kernel.pbMessageSystem: trades, evolutions and map
# events), read the way core reads pbMessageDisplay (with_message), whose arguments they take after a position. One
# with no window or no text is left to the game.
PokeAccess::Game.define("uranium") do
  kernel("pbMessageDisplaySystem", :around) do |args, nxt|
    next nxt.call unless args[1] && args[2].is_a?(String)
    PokeAccess.with_message(args[1], args[2], args[3..-1]) { nxt.call }
  end
end
