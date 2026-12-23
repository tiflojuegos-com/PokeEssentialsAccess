# The professor's test in Lucille's memory (map 265): the professor (event 1) asks three questions in menus, and each wrong
# answer jumps to the label "wrong", at the end of the page, which starts the test over.
PokeAccess::Game.define("uranium") do
  mechanic(:state, 265) do
    auto
    right_choice 1, :avoids => { :jumps => "wrong" }
  end
end
