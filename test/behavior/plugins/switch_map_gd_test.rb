# Switch Map (plugins/switch_map.rb): the action button's region switch repaints the Pokedex area page for the next
# region with no drawPage, said again as painted.
class SwitchMapGdTest < PokeAccessTest
  test "the area page switched to the next region is said as it paints it" do
    scene = PokemonPokedexInfo_Scene.new
    scene.drawPage(2)
    SpeakCapture.clear
    scene.toggle_area_region
    assert_equal [["Area unknown, Johto", true]], SpeakCapture.log
  end
end
