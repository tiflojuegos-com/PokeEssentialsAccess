# Royal's copy of the DBK battler panel draws the purple star (shiny_ur) for a super shiny, as its party and summary
# do, so the panel's shiny word is the party's, which plugins/sky_base.rb tells apart. It colours no stat by the nature. The
# battle box paints that star over the plain one (draw_shiny_icon), so only the purple one is said.
PokeAccess::Game.define("royal_common") do
  override("PokeAccess::Battle", :marks_of) do |_mod, original, _args|
    words = original.call
    words.delete(PokeAccess::I18n.t(:pk_shiny)) if words.include?(PokeAccess::I18n.t(:pk_super_shiny))
    words
  end
  override("PokeAccess::DBKBattlerInfo", :nature_line) { |_mod, _original, _args| nil }
  override("PokeAccess::DBKBattlerInfo", :shiny_word) { |_mod, _original, args| PokeAccess::Party.shiny_word(args[0]) }
end
