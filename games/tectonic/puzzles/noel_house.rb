# Noel's House (map 197): a book out of place in the bookcase (event 1), pulled from below facing up, shifts the
# bookcase aside (its self switch A) and shows the door to the Hidden Room. The book is the answer.
PokeAccess::Game.define("tectonic") do
  mechanic(:state, 197) do
    auto
    name 1, :tec_noel_book, :assist => true, :when => lambda { |_ev| !$game_self_switches[[197, 1, "A"]] }
  end
end
