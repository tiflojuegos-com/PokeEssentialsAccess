# Lisbon's extra gym (map 220): touch tiles across three rows ask a question each, and only Cristiano lets the player
# on (switches 288, 289 and 290); a wrong answer jumps them back two tiles. With the puzzle assist the right option is
# said as each menu opens.
PokeAccess::Game.define("iberia") do
  mechanic(:state, 220) do
    auto
    right_choice [8, 9], :takes => { :switch => 288, :to => true }
    right_choice [10, 11, 12, 13, 14], :takes => { :switch => 289, :to => true }
    right_choice [15, 16, 17], :takes => { :switch => 290, :to => true }
  end
end
