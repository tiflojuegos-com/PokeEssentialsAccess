# Royal's Pokedex shows a form shiny or not, on the left and right arrows of the forms page, by its sprites alone: the
# page paints the same name for both, so the shiny one is said.
PokeAccess::Game.define("royal") do
  override("PokeAccess::PokedexInfoV21", :page_text) do |mod, original, args|
    text = original.call
    scene, page = args
    shiny = text && mod.page_id(scene, page) == :page_forms && PokeAccess.ivar(scene, :@shiny)
    shiny ? "#{text}, #{PokeAccess::I18n.t(:pk_shiny)}" : text
  end
end
