# Rocket Base of Dian (maps 513 to 516): three doors ask a number, 367, 1991 and 2845, each compared with a fixed value,
# so the core says it with the puzzle assist. The note behind the poster of map 515 (event 8, its second page) paints one
# letter of each of its four lines in another colour, the clue to 2845: each is that far into its line, spaces left out.
# The line after it reads the note's lines and its coloured letters as they are painted, and with the assist the rule.
PokeAccess::Game.define("beyonddx") do
  mechanic(:state, 515) do
    auto
    on_reach 8, { :text => 1 }, :bdx_dian_poster_letters
    on_reach 8, { :text => 1 }, :bdx_dian_poster_code, :assist => true
  end
end
