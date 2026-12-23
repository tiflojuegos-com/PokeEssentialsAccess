# A recipe of Perseida's workbench (0227_Item Crafter) may make more than one: the third field of its row, which the screen
# multiplies into the amount it paints.
PokeAccess::Game.define("perseida") do
  override("PokeAccess::ItemCrafting", :recipe_yield) do |_mod, _original, args|
    row = (PokeAccess.ivar(args[0], :@stock)[args[1]] rescue nil)
    made = row.is_a?(Array) ? row[2] : nil
    made.is_a?(Integer) && made > 1 ? made : nil
  end
end
