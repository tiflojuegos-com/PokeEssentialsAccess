# The Palmeral (map 76): a hidden entrance in the rock (event 14, no graphic, used with the action button) leads to
# Celebi's cave. Only with the puzzle assist is it listed, as the hidden entrance it is.
PokeAccess::Game.define("iberia") do
  mechanic(:state, 76) do
    auto
    name 14, :ib_palmeral_entrance, :assist => true
    hide 14, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
  end
end
