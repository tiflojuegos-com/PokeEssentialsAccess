# Realidea's party panel writes its HP figures at x 1000, off its bitmap (@hpX, @hpY): only the bar shows. Its summary
# leaves out the marks, which its PC paints, and paints the original trainer in one colour, which tells no sex.
PokeAccess::Game.define("realidea") do
  override("PokeAccess::Summary", :marks_line) { |_mod, _original, _args| nil }
  override("PokeAccess::Summary", :ot_sex) { |_mod, _original, _args| nil }
  override("PokeAccess::Party", :panel_hp_figures?) { |_mod, _original, _args| false }
end
