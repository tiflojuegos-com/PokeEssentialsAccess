# The moves page of Royal's summary ("Cambios en LBDS" 038_UI_Summary, drawPageFour) draws each move's category under its
# type, as the page that asks which move to forget does; the summary World Frontier opens locked has no move cursor to
# tell it.
PokeAccess::Game.define("royal_common") do
  override("PokeAccess::Summary", :listed_category) do |_mod, _original, args|
    PokeAccess::MoveInfo.category_word(args[1].display_category(args[0]))
  end
end
