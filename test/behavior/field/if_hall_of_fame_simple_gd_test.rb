# Hoenn's end-of-part Hall of Fame (games/infinitefusion_hoenn/hall_of_fame.rb), as HallOfFameSimple_Scene runs it: the
# team it shows as sprites alone, its two-line welcome, the line with the date and the game mode, the completion box no
# message follows, and the member panel it inherits, read once though the reader is bound to its parent too.

# The scene down to its paints; the member panel is the engine stub's.
class HallOfFameSimple_Scene < HallOfFame_Scene
  def initialize(team); @team = team; end

  def pbStartSceneEntry; @hallEntry = @team; end

  def writeWelcome
    pbDrawTextPositions(nil, [["Pokémon Infinite Fusion 2: Hoenn", 256, 304, 2]])
    pbDrawTextPositions(nil, [["Part 1", 256, 334, 2]])
  end

  def writeInfo
    pbDrawTextPositions(nil, [["Pokémon Infinite Fusion 2: Hoenn (Part 1)", 256, 304, 2]])
    pbDrawTextPositions(nil, [["2026-12-22", 120, 334, 2]])
    pbDrawTextPositions(nil, [["Classic mode (Normal)", 356, 334, 2]])
  end

  def writeTrainerData
    Window_AdvancedTextPokemon.new.text = "<ac>PIF2 (Part 1) - Completion       </ac>Classic mode (Normal)<br>" \
                                          "Pokédex:<r>40 / 501<br>Side Quests:<r>12 / 34<br>"
  end
end

class IfHallOfFameSimpleGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "games", "infinitefusion_hoenn", "hall_of_fame.rb")
  Member = Struct.new(:name, :shiny, :egg) do
    def shiny?; shiny; end
    def egg?; egg; end
  end

  # Evaluates the profile file once, as boot does, its hooks bound to the scene above.
  def self.load_profile
    eval(Harness.source(PATH), TOPLEVEL_BINDING, PATH)
  end
  load_profile

  test "the team shown is said as the scene opens, with what only the sprite tells" do
    HallOfFameSimple_Scene.new([Member.new("Mudmo", true, false), Member.new("Rayo", false, false),
                                Member.new("Egg", false, true)]).pbStartSceneEntry
    list = "Mudmo #{PokeAccess::I18n.t(:pk_shiny)}, Rayo, #{PokeAccess::I18n.t(:hof_egg)}"
    assert_equal [[PokeAccess::I18n.t(:load_party, :list => list), false]], SpeakCapture.log
  end

  test "the member panel it inherits is read once" do
    HallOfFameSimple_Scene.new([]).writePokemonData(Poke.build(:name => "Chispa", :level => 50), -1)
    assert_equal [["No. 025, Chispa Lv. 50", false]], SpeakCapture.log
  end

  test "an empty team says nothing" do
    HallOfFameSimple_Scene.new([]).pbStartSceneEntry
    assert_nothing_spoken
  end

  test "the welcome, the date and mode and the completion box are said once each, queued, as painted" do
    scene = HallOfFameSimple_Scene.new([])
    scene.writeWelcome
    scene.writeInfo
    scene.writeTrainerData
    assert_equal [["Pokémon Infinite Fusion 2: Hoenn, Part 1", false],
                  ["Pokémon Infinite Fusion 2: Hoenn (Part 1), 2026-12-22, Classic mode (Normal)", false],
                  ["PIF2 (Part 1) - Completion Classic mode (Normal), Pokédex: 40 / 501, Side Quests: 12 / 34", false]],
                 SpeakCapture.log
  end
end
